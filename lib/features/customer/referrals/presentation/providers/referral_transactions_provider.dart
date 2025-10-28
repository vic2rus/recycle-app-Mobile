import 'package:flutter/foundation.dart';

import '../../../history/data/datasources/transactions_remote_datasource.dart';
import '../../../history/data/models/redemption_transaction.dart';

/// Provider for referral redemptions transactions, paginated with bucket filter.
class ReferralTransactionsProvider extends ChangeNotifier {
  final TransactionsRemoteDataSource remote;

  final List<RedemptionTransaction> _transactions = [];
  bool _isLoading = false;
  bool _isRefreshing = false;
  bool _hasMore = true;
  int _currentPage = 0;
  final int _perPage = 15;
  String? _errorMessage;

  ReferralTransactionsProvider({required this.remote});

  List<RedemptionTransaction> get transactions => List.unmodifiable(_transactions);
  bool get isLoading => _isLoading;
  bool get isRefreshing => _isRefreshing;
  bool get hasMore => _hasMore;
  int get currentPage => _currentPage;
  int get perPage => _perPage;
  String? get errorMessage => _errorMessage;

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
      final page = await remote.getTransactions(
        perPage: _perPage,
        page: nextPage,
        bucket: 'referral',
      );
      _transactions.addAll(page.items);
      _currentPage = page.currentPage;
      _hasMore = page.hasMore;
    } catch (e) {
      _errorMessage = 'Failed to load referral transactions';
    } finally {
      _isLoading = false;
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
    notifyListeners();
  }
}