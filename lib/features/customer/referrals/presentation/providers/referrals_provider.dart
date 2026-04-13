import 'package:flutter/foundation.dart';

import '../../data/datasources/referrals_remote_datasource.dart';
import '../../data/datasources/referrals_local_datasource.dart';
import '../../data/models/referral_code_model.dart';
import '../../data/models/referral_item.dart';

class ReferralsProvider extends ChangeNotifier {
  final ReferralsRemoteDataSource remote;
  final ReferralsLocalDataSource local;

  String? _code;
  String? _link;
  bool _isLoading = false;
  String? _errorMessage;
  bool _loadedOnce = false;

  // Collections state
  final List<ReferralItem> _collections = [];
  bool _isCollectionsLoading = false;
  bool _isLoadingMore = false;
  String? _collectionsError;
  int _currentPage = 0;
  int _lastPage = 0;

  ReferralsProvider({required this.remote, required this.local});

  String? get referralCode => _code;
  String? get referralLink => _link;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  List<ReferralItem> get collections => List.unmodifiable(_collections);
  bool get isCollectionsLoading => _isCollectionsLoading;
  bool get isLoadingMore => _isLoadingMore;
  String? get collectionsError => _collectionsError;
  bool get hasMoreCollections => _currentPage < _lastPage;

  Future<void> loadIfNeeded() async {
    if (_loadedOnce) return;
    _loadedOnce = true;

    try {
      // Try local cache first
      final cached = await local.getReferralCode();
      if (cached != null) {
        _applyModel(cached);
      }
    } catch (_) {
      // ignore local errors
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final model = await remote.getReferralCode();
      _applyModel(model);
      await local.saveReferralCode(model);
    } catch (e) {
      _errorMessage = 'Failed to load referral code';
      if (kDebugMode) {
        debugPrint('ReferralsProvider: Error fetching referral code: $e');
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void _applyModel(ReferralCodeModel model) {
    _code = model.code;
    _link = model.link;
    notifyListeners();
  }

  /// Initial fetch of referral collections, resets existing items.
  Future<void> fetchCollectionsInitial({int perPage = 15}) async {
    if (_isCollectionsLoading) return;
    _isCollectionsLoading = true;
    _collectionsError = null;
    _collections.clear();
    _currentPage = 0;
    _lastPage = 0;
    notifyListeners();

    try {
      final page = await remote.getReferralCollections(perPage: perPage, page: 1);
      _collections.addAll(_sortedByQualifiedDesc(page.items));
      _collections.sort((a, b) {
        final DateTime ad = a.qualifiedAt ?? a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        final DateTime bd = b.qualifiedAt ?? b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        return bd.compareTo(ad);
      });
      _currentPage = page.currentPage;
      _lastPage = page.lastPage;
    } catch (e) {
      _collectionsError = 'Failed to load referrals';
      if (kDebugMode) debugPrint('ReferralsProvider: collections initial error: $e');
    } finally {
      _isCollectionsLoading = false;
      notifyListeners();
    }
  }

  /// Load next page when user reaches the bottom.
  Future<void> loadMoreCollections({int perPage = 15}) async {
    if (_isLoadingMore) return;
    if (!hasMoreCollections) return;
    _isLoadingMore = true;
    notifyListeners();

    try {
      final nextPage = _currentPage + 1;
      final page = await remote.getReferralCollections(perPage: perPage, page: nextPage);
      _collections.addAll(_sortedByQualifiedDesc(page.items));
      _collections.sort((a, b) {
        final DateTime ad = a.qualifiedAt ?? a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        final DateTime bd = b.qualifiedAt ?? b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        return bd.compareTo(ad);
      });
      _currentPage = page.currentPage;
      _lastPage = page.lastPage;
    } catch (e) {
      if (kDebugMode) debugPrint('ReferralsProvider: collections load more error: $e');
    } finally {
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  List<ReferralItem> _sortedByQualifiedDesc(List<ReferralItem> items) {
    final list = List<ReferralItem>.from(items);
    list.sort((a, b) {
      final DateTime ad = a.qualifiedAt ?? a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      final DateTime bd = b.qualifiedAt ?? b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      return bd.compareTo(ad);
    });
    return list;
  }
}