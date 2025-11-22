import '../../data/models/recent_submission_model.dart';
import '../../../recycle/data/models/submission_preview.dart';

/// Abstract repository interface for submissions data operations.
abstract class SubmissionsRepository {
  /// Fetch recent submissions for the authenticated customer.
  Future<List<RecentSubmissionModel>> getRecentSubmissions({
    int perPage = 5,
    int page = 1,
    bool includeItems = true,
  });

  /// Preview points for a proposed submission.
  Future<SubmissionPreview> previewSubmission({
    required List<Map<String, int>> items,
  });

  /// Create a submission request.
  Future<RecentSubmissionModel> createSubmission({
    required String type,
    int? locationId, // Optional for pickup, required for dropoff
    required List<Map<String, dynamic>> items,
    int? customerAddressId,
    String? pickupAddressLine,
    String? pickupLatitude,
    String? pickupLongitude,
    String? pickupNotes,
  });
}