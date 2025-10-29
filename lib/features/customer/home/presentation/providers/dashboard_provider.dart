import 'package:flutter/foundation.dart';
import '../../data/models/dashboard_model.dart';
import '../../data/models/points_model.dart';
import '../../data/models/submissions_model.dart';
import '../../data/models/referrals_model.dart';
import '../../data/models/recent_submission_model.dart';
import '../../domain/repositories/dashboard_repository.dart';
import '../../domain/repositories/submissions_repository.dart';

/// Enum representing different dashboard loading states for UI management
enum DashboardState {
  initial,
  loading,
  loaded,
  error,
}

/// Provider for managing dashboard data state and operations throughout the customer home feature
class DashboardProvider extends ChangeNotifier {
  final DashboardRepository _dashboardRepository;
  final SubmissionsRepository _submissionsRepository;
  bool _disposed = false;

  DashboardProvider({
    required DashboardRepository dashboardRepository,
    required SubmissionsRepository submissionsRepository,
  })  : _dashboardRepository = dashboardRepository,
        _submissionsRepository = submissionsRepository;

  // Private state variables
  DashboardState _state = DashboardState.initial;
  DashboardModel? _dashboardData;
  String? _errorMessage;

  // Public getters
  DashboardState get state => _state;
  DashboardModel? get dashboardData => _dashboardData;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _state == DashboardState.loading;
  bool get hasData => _state == DashboardState.loaded && _dashboardData != null;

  /// Fetch dashboard data from repository and update state accordingly
  Future<void> fetchDashboardData() async {
    if (_disposed) return; // Check if provider is disposed

    _setState(DashboardState.loading);
    _clearError();

    try {
      // Fetch dashboard data and recent submissions concurrently
      final results = await Future.wait([
        _dashboardRepository.getDashboardData(),
        _submissionsRepository.getRecentSubmissions(
            perPage: 15, page: 1, includeItems: true),
      ]);

      if (_disposed) return; // Check again before updating state

      final dashboardData = results[0] as DashboardModel;
      final recentSubmissions = results[1] as List<RecentSubmissionModel>;

      // Update dashboard data with real submissions
      _dashboardData = DashboardModel(
        points: dashboardData.points,
        submissions: dashboardData.submissions,
        referrals: dashboardData.referrals,
        currentAchievement: dashboardData.currentAchievement,
        topDeals: dashboardData.topDeals,
        recentSubmissions: recentSubmissions,
      );
      _setState(DashboardState.loaded);
    } catch (e) {
      if (_disposed) return;

      if (kDebugMode) {
        print('Dashboard fetch error: ${e.toString()}');
      }
      _setError('Failed to load dashboard data: ${e.toString()}');
      _setState(DashboardState.error);
    }
  }

  /// Load cached data immediately (if available) then refresh in background
  /// This provides instant UI feedback while fetching fresh data
  Future<void> loadCachedDataThenRefresh() async {
    if (_disposed) return;

    _clearError();

    try {
      // Try to get cached data first
      final cachedData = await _dashboardRepository.getCachedDashboardData();
      
      if (cachedData != null && !_disposed) {
        // Set cached data immediately without showing loading state
        _dashboardData = cachedData;
        _setState(DashboardState.loaded);
        
        if (kDebugMode) {
          print('DashboardProvider: Loaded cached data, refreshing in background');
        }
        
        // Refresh data silently in background
        await silentRefreshDashboardData();
      } else {
        // No cache available, fetch normally with loading state
        if (kDebugMode) {
          print('DashboardProvider: No cache found, fetching with loading state');
        }
        await fetchDashboardData();
      }
    } catch (e) {
      if (_disposed) return;

      if (kDebugMode) {
        print('DashboardProvider: Error in loadCachedDataThenRefresh: $e');
      }
      
      // Fall back to normal fetch if cache loading fails
      await fetchDashboardData();
    }
  }

  /// Refresh dashboard data by fetching from repository again
  Future<void> refreshDashboardData() async {
    await fetchDashboardData();
  }

  /// Silently refresh dashboard data without showing loading state
  /// This is useful for background updates when app resumes
  Future<void> silentRefreshDashboardData() async {
    if (_disposed) return;

    _clearError();

    try {
      // Fetch dashboard data and recent submissions concurrently
      final results = await Future.wait([
        _dashboardRepository.getDashboardData(),
        _submissionsRepository.getRecentSubmissions(
            perPage: 15, page: 1, includeItems: true),
      ]);

      if (_disposed) return; // Check again before updating state

      final dashboardData = results[0] as DashboardModel;
      final recentSubmissions = results[1] as List<RecentSubmissionModel>;

      // Update dashboard data with real submissions without changing loading state
      _dashboardData = DashboardModel(
        points: dashboardData.points,
        submissions: dashboardData.submissions,
        referrals: dashboardData.referrals,
        currentAchievement: dashboardData.currentAchievement,
        topDeals: dashboardData.topDeals,
        recentSubmissions: recentSubmissions,
      );
      
      // Only notify listeners without changing state to loading
      if (!_disposed) {
        notifyListeners();
      }
    } catch (e) {
      if (_disposed) return;

      if (kDebugMode) {
        print('Silent dashboard refresh error: ${e.toString()}');
      }
      // Don't show error state for silent refresh, just log it
    }
  }

  /// Load sample data for testing UI components - focused on basic dashboard structure
  Future<void> loadSampleData() async {
    if (_disposed) return;

    _setState(DashboardState.loading);
    _clearError();

    // Simulate network delay for realistic loading experience
    await Future.delayed(const Duration(milliseconds: 800));

    if (_disposed) return;

    _dashboardData = DashboardModel(
      points: const PointsModel(
        totalBalance: 0,
        submissionBalance: 0,
        referralBalance: 0,
      ),
      submissions: const SubmissionsModel(
        totalCount: 0,
        approvedCount: 0,
        pendingCount: 0,
        inReviewCount: 0,
        rejectedCount: 0,
      ),
      referrals: const ReferralsModel(
        totalCount: 0,
        qualifiedCount: 0,
      ),
      currentAchievement: null,
      topDeals: [],
      recentSubmissions: [], // Empty list - real data will be fetched from API
    );

    _setState(DashboardState.loaded);
  }

  // Private helper methods
  void _setState(DashboardState newState) {
    if (_disposed) return;
    _state = newState;
    notifyListeners();
  }

  void _setError(String error) {
    _errorMessage = error;
  }

  void _clearError() {
    _errorMessage = null;
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
