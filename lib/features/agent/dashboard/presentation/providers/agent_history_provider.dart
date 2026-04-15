import 'package:flutter/foundation.dart';
import '../../data/models/agent_submission_model.dart';
import '../../domain/repositories/agent_submissions_repository.dart';

/// Enum representing date range filter options.
enum DateRangeFilter {
  today,
  thisWeek,
  thisMonth,
  allTime,
}

/// Enum representing status filter options.
enum StatusFilter {
  all,
  approved,
  rejected,
  pending,
  inReview,
}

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

  // Filter state variables
  DateRangeFilter _selectedDateRange = DateRangeFilter.allTime;
  StatusFilter _selectedStatus = StatusFilter.all;

  // Cached filtered list — invalidated whenever _submissions, _selectedDateRange, or _selectedStatus changes.
  List<AgentSubmissionModel>? _cachedFilteredSubmissions;

  // Public getters
  List<AgentSubmissionModel> get submissions => List.unmodifiable(_submissions);
  bool get isInitialLoading => _isInitialLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get hasMore => _hasMore;
  int get currentPage => _currentPage;
  String? get errorMessage => _errorMessage;
  bool get hasData => _submissions.isNotEmpty;
  
  // Filter getters
  DateRangeFilter get selectedDateRange => _selectedDateRange;
  StatusFilter get selectedStatus => _selectedStatus;

  /// Get filtered submissions based on current filter settings (cached).
  List<AgentSubmissionModel> get filteredSubmissions {
    return _cachedFilteredSubmissions ??= _submissions.where((submission) {
      if (!_matchesDateRange(submission)) return false;
      if (!_matchesStatus(submission)) return false;
      return true;
    }).toList();
  }

  /// Invalidate the filtered submissions cache.
  void _invalidateFilterCache() {
    _cachedFilteredSubmissions = null;
  }

  /// Check if submission matches the selected date range filter.
  bool _matchesDateRange(AgentSubmissionModel submission) {
    if (_selectedDateRange == DateRangeFilter.allTime) return true;
    
    final now = DateTime.now();
    final submissionDate = submission.createdAt;
    
    switch (_selectedDateRange) {
      case DateRangeFilter.today:
        return submissionDate.year == now.year &&
            submissionDate.month == now.month &&
            submissionDate.day == now.day;
      case DateRangeFilter.thisWeek:
        final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
        final startOfWeekDate = DateTime(startOfWeek.year, startOfWeek.month, startOfWeek.day);
        return submissionDate.isAfter(startOfWeekDate) || 
            (submissionDate.year == startOfWeekDate.year &&
             submissionDate.month == startOfWeekDate.month &&
             submissionDate.day == startOfWeekDate.day);
      case DateRangeFilter.thisMonth:
        return submissionDate.year == now.year && submissionDate.month == now.month;
      case DateRangeFilter.allTime:
        return true;
    }
  }

  /// Check if submission matches the selected status filter.
  bool _matchesStatus(AgentSubmissionModel submission) {
    if (_selectedStatus == StatusFilter.all) return true;
    
    final status = submission.status.toLowerCase();
    
    switch (_selectedStatus) {
      case StatusFilter.all:
        return true;
      case StatusFilter.approved:
        return status == 'approved';
      case StatusFilter.rejected:
        return status == 'rejected';
      case StatusFilter.pending:
        return status == 'pending';
      case StatusFilter.inReview:
        return status == 'in_review';
    }
  }

  /// Get total submissions count from filtered list.
  int get totalSubmissions => filteredSubmissions.length;

  /// Get total points from filtered submissions.
  int get totalPoints {
    return filteredSubmissions.fold<int>(
      0,
      (sum, submission) => sum + submission.proposedTotalPoints,
    );
  }

  /// Set date range filter and notify listeners.
  void setDateRange(DateRangeFilter range) {
    if (_selectedDateRange != range) {
      _selectedDateRange = range;
      _invalidateFilterCache();
      _notifyListeners();
    }
  }

  /// Set status filter and notify listeners.
  void setStatusFilter(StatusFilter status) {
    if (_selectedStatus != status) {
      _selectedStatus = status;
      _invalidateFilterCache();
      _notifyListeners();
    }
  }

  /// Reset all filters to default values.
  void resetFilters() {
    _selectedDateRange = DateRangeFilter.allTime;
    _selectedStatus = StatusFilter.all;
    _invalidateFilterCache();
    _notifyListeners();
  }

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
      _invalidateFilterCache();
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
      _invalidateFilterCache();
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
    _invalidateFilterCache();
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

