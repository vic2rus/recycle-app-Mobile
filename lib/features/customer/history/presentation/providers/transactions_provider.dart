import 'package:flutter/foundation.dart';
import 'package:recycler_app_mobile/core/network/network_exceptions.dart';
import '../../data/datasources/transactions_remote_datasource.dart';
import '../../data/models/redemption_transaction.dart';

class TransactionsProvider extends ChangeNotifier {
  final TransactionsRemoteDataSource remote;

  final List<RedemptionTransaction> _transactions = [];
  bool _isLoading = false;
  bool _isRefreshing = false;
  bool _hasMore = true;
  int _currentPage = 0;
  int _perPage = 15;
  String? _errorMessage;
  bool _isTransferring = false;

  TransactionsProvider({required this.remote});

  List<RedemptionTransaction> get transactions => List.unmodifiable(_transactions);
  bool get isLoading => _isLoading;
  bool get isRefreshing => _isRefreshing;
  bool get hasMore => _hasMore;
  int get currentPage => _currentPage;
  int get perPage => _perPage;
  String? get errorMessage => _errorMessage;
  bool get isTransferring => _isTransferring;

  Future<void> loadInitial() async {
    if (_transactions.isNotEmpty) return;
    await refresh();
  }

  Future<void> refresh() async {
    if (_isRefreshing) return;
    _isRefreshing = true;
    _errorMessage = null;
    _transactions.clear();
    _currentPage = 0;
    _hasMore = true;
    notifyListeners();
    await _loadMoreInternal();
    _isRefreshing = false;
    notifyListeners();
  }

  Future<void> loadMore() async {
    if (_isLoading || !_hasMore) return;
    await _loadMoreInternal();
  }

  Future<void> _loadMoreInternal() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final nextPage = _currentPage + 1;
      // Filter to submissions bucket for Point History redemptions
      final page = await remote.getTransactions(
        perPage: _perPage,
        page: nextPage,
        bucket: 'submission',
      );
      _transactions.addAll(page.items);
      _currentPage = page.currentPage;
      _hasMore = page.hasMore;
    } catch (e) {
      _errorMessage = 'Failed to load transactions';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setPerPage(int value) {
    if (value <= 0) return;
    _perPage = value;
  }

  Future<RedemptionTransaction?> initiateTransfer({
    required int points,
    required int accountId,
    required String narration,
    required String idempotencyKey,
    required String debitCurrency,
    required String beneficiaryName,
    required String password,
    String? callbackUrl,
    Map<String, dynamic>? meta,
  }) async {
    _isTransferring = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final tx = await remote.initiateTransfer(
        points: points,
        accountId: accountId,
        narration: narration,
        idempotencyKey: idempotencyKey,
        debitCurrency: debitCurrency,
        beneficiaryName: beneficiaryName,
        password: password,
        callbackUrl: callbackUrl,
        meta: meta,
      );
      _transactions.insert(0, tx);
      notifyListeners();
      return tx;
    } catch (e) {
      if (e is NetworkException) {
        _errorMessage = e.message;
      } else {
        _errorMessage = 'Failed to initiate transfer';
      }
      notifyListeners();
      return null;
    } finally {
      _isTransferring = false;
      notifyListeners();
    }
  }

  /// Reset provider state when user logs out or switches accounts.
  void reset() {
    _transactions.clear();
    _isLoading = false;
    _isRefreshing = false;
    _hasMore = true;
    _currentPage = 0;
    _errorMessage = null;
    _isTransferring = false;
    notifyListeners();
  }
}