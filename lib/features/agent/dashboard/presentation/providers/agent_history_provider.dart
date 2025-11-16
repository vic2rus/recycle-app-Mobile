import 'package:flutter/foundation.dart';
import '../../data/models/agent_submission_model.dart';
import '../../domain/repositories/agent_submissions_repository.dart';

/// Provider for managing agent submissions history with pagination support.
class AgentHistoryProvider extends ChangeNotifier {
  final AgentSubmissionsRepository _repository;
  bool _disposed = false;

  AgentHistoryProvider({
    required AgentSubmissionsRepository repository,
  }) : _repository = repository;

  // State variables
  final List<AgentSubmissionModel> _submissions = [];
  bool _isInitialLoading = false;
  bool _isLoadingMore = false;
  bool _hasMore = true;
  int _currentPage = 1;
  String? _errorMessage;
  static const int _perPage = 15;

  // Public getters
  List<AgentSubmissionModel> get submissions => List.unmodifiable(_submissions);
  bool get isInitialLoading => _isInitialLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get hasMore => _hasMore;
  int get currentPage => _currentPage;
  String? get errorMessage => _errorMessage;
  bool get hasData => _submissions.isNotEmpty;

  /// Load initial submissions (page 1) - shows all submissions regardless of status.
  Future<void> loadInitialSubmissions() async {
    if (_disposed || _isInitialLoading) return;

    _isInitialLoading = true;
    _errorMessage = null;
    _notifyListeners();

    try {
      final newSubmissions = await _repository.getAgentSubmissions(
        perPage: _perPage,
        page: 1,
        // No status filter - fetch all submissions
      );

      if (_disposed) return;

      _submissions.clear();
      _submissions.addAll(newSubmissions);
      _currentPage = 1;
      _hasMore = newSubmissions.length >= _perPage;
      _isInitialLoading = false;
      _notifyListeners();
    } catch (e) {
      if (_disposed) return;

      if (kDebugMode) {
        print('Agent history initial load error: ${e.toString()}');
      }
      _errorMessage = 'Failed to load submissions: ${e.toString()}';
      _isInitialLoading = false;
      _notifyListeners();
    }
  }

  /// Load more submissions for pagination - fetches next page.
  Future<void> loadMoreSubmissions() async {
    if (_disposed || _isLoadingMore || !_hasMore || _isInitialLoading) return;

    _isLoadingMore = true;
    _errorMessage = null;
    _notifyListeners();

    try {
      final nextPage = _currentPage + 1;
      final newSubmissions = await _repository.getAgentSubmissions(
        perPage: _perPage,
        page: nextPage,
        // No status filter - fetch all submissions
      );

      if (_disposed) return;

      _submissions.addAll(newSubmissions);
      _currentPage = nextPage;
      _hasMore = newSubmissions.length >= _perPage;
      _isLoadingMore = false;
      _notifyListeners();
    } catch (e) {
      if (_disposed) return;

      if (kDebugMode) {
        print('Agent history load more error: ${e.toString()}');
      }
      _errorMessage = 'Failed to load more submissions: ${e.toString()}';
      _isLoadingMore = false;
      _notifyListeners();
    }
  }

  /// Refresh submissions - pull to refresh functionality.
  Future<void> refreshSubmissions() async {
    if (_disposed) return;

    // Reset state and reload from page 1
    _submissions.clear();
    _currentPage = 1;
    _hasMore = true;
    _errorMessage = null;

    await loadInitialSubmissions();
  }

  /// Clear error message.
  void clearError() {
    _errorMessage = null;
    _notifyListeners();
  }

  // Private helper to notify listeners safely
  void _notifyListeners() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

