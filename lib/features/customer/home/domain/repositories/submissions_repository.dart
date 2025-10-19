import '../../data/models/recent_submission_model.dart';

/// Abstract repository interface for submissions data operations.
abstract class SubmissionsRepository {
  /// Fetch recent submissions for the authenticated customer.
  Future<List<RecentSubmissionModel>> getRecentSubmissions({
    int perPage = 5,
    int page = 1,
    bool includeItems = true,
  });
}