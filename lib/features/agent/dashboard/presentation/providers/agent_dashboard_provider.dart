import 'package:flutter/foundation.dart';
import '../../data/models/agent_submission_model.dart';
import '../../domain/repositories/agent_submissions_repository.dart';
import '../../domain/repositories/deals_repository.dart';
import '../../../../customer/home/data/models/top_deal_model.dart';

/// Enum representing different dashboard loading states for UI management
enum AgentDashboardState {
  initial,
  loading,
  loaded,
  error,
}

/// Provider for managing agent dashboard data state and operations.
class AgentDashboardProvider extends ChangeNotifier {
  final AgentSubmissionsRepository _submissionsRepository;
  final DealsRepository _dealsRepository;
  bool _disposed = false;

  AgentDashboardProvider({
    required AgentSubmissionsRepository submissionsRepository,
    required DealsRepository dealsRepository,
  })  : _submissionsRepository = submissionsRepository,
        _dealsRepository = dealsRepository;

  // Private state variables
  AgentDashboardState _state = AgentDashboardState.initial;
  int _totalConfirmedPoints = 0;
  List<AgentSubmissionModel> _approvedSubmissions = [];
  List<AgentSubmissionModel> _allSubmissions = [];
  List<TopDealModel> _topDeals = [];
  String? _errorMessage;

  // Public getters
  AgentDashboardState get state => _state;
  int get totalConfirmedPoints => _totalConfirmedPoints;
  List<AgentSubmissionModel> get approvedSubmissions => _approvedSubmissions;
  List<AgentSubmissionModel> get allSubmissions => _allSubmissions;
  List<TopDealModel> get topDeals => _topDeals;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _state == AgentDashboardState.loading;
  bool get hasData => _state == AgentDashboardState.loaded;

  /// Fetch agent dashboard data from repository and update state accordingly.
  Future<void> fetchDashboardData() async {
    if (_disposed) return;

    _setState(AgentDashboardState.loading);
    _clearError();

    try {
      // Fetch total confirmed points, approved submissions (for balance card), all submissions (for list), and deals concurrently
      final results = await Future.wait([
        _submissionsRepository.getTotalConfirmedPoints(),
        _submissionsRepository.getApprovedSubmissions(perPage: 10, page: 1),
        _submissionsRepository.getAgentSubmissions(perPage: 10, page: 1),
        _dealsRepository.getDeals(),
      ]);

      if (_disposed) return;

      _totalConfirmedPoints = results[0] as int;
      _approvedSubmissions = results[1] as List<AgentSubmissionModel>;
      _allSubmissions = results[2] as List<AgentSubmissionModel>;
      _topDeals = results[3] as List<TopDealModel>;

      _setState(AgentDashboardState.loaded);
    } catch (e) {
      if (_disposed) return;

      if (kDebugMode) {
        print('Agent dashboard fetch error: ${e.toString()}');
      }
      _setError('Failed to load dashboard data: ${e.toString()}');
      _setState(AgentDashboardState.error);
    }
  }

  /// Refresh dashboard data by fetching from repository again.
  Future<void> refreshDashboardData() async {
    await fetchDashboardData();
  }

  /// Silently refresh dashboard data without showing loading state.
  Future<void> silentRefreshDashboardData() async {
    if (_disposed) return;

    _clearError();

    try {
      // Fetch total confirmed points, approved submissions (for balance card), all submissions (for list), and deals concurrently
      final results = await Future.wait([
        _submissionsRepository.getTotalConfirmedPoints(),
        _submissionsRepository.getApprovedSubmissions(perPage: 10, page: 1),
        _submissionsRepository.getAgentSubmissions(perPage: 10, page: 1),
        _dealsRepository.getDeals(),
      ]);

      if (_disposed) return;

      _totalConfirmedPoints = results[0] as int;
      _approvedSubmissions = results[1] as List<AgentSubmissionModel>;
      _allSubmissions = results[2] as List<AgentSubmissionModel>;
      _topDeals = results[3] as List<TopDealModel>;
      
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

  // Private helper methods
  void _setState(AgentDashboardState newState) {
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

