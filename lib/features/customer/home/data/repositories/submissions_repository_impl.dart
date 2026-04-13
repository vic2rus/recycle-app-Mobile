import '../../domain/repositories/submissions_repository.dart';
import '../datasources/submissions_remote_datasource.dart';
import '../models/recent_submission_model.dart';
import '../../../recycle/data/models/submission_preview.dart';

/// Concrete implementation of SubmissionsRepository that coordinates data sources.
class SubmissionsRepositoryImpl implements SubmissionsRepository {
  final SubmissionsRemoteDataSource _remoteDataSource;

  const SubmissionsRepositoryImpl(this._remoteDataSource);

  @override
  Future<List<RecentSubmissionModel>> getRecentSubmissions({
    int perPage = 5,
    int page = 1,
    bool includeItems = true,
  }) async {
    // Fetch raw submissions from remote data source
    final submissions = await _remoteDataSource.getRecentSubmissions(
      perPage: perPage,
      page: page,
      includeItems: includeItems,
    );

    // Flatten submission items so UI displays item-level entries
    final List<RecentSubmissionModel> flattened = [];
    for (final s in submissions) {
      if (s.items.isEmpty) continue; // skip submissions without items
      for (final item in s.items) {
        flattened.add(RecentSubmissionModel(
          id: s.id,
          userId: s.userId,
          status: s.status,
          approvedAt: s.approvedAt,
          rejectedAt: s.rejectedAt,
          rejectionReason: s.rejectionReason,
          dropoffId: s.dropoffId,
          locationId: s.locationId,
          reviewedByAgentId: s.reviewedByAgentId,
          reviewStartedAt: s.reviewStartedAt,
          reviewTakenOverAt: s.reviewTakenOverAt,
          imagePath: s.imagePath,
          createdAt: s.createdAt, // use submission createdAt per requirement
          updatedAt: s.updatedAt,
          itemsCount: 1,
          items: [item],
        ));
      }
    }

    // Order by most recent (submission createdAt) and take top 5
    flattened.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return flattened.take(5).toList();
  }

  @override
  Future<SubmissionPreview> previewSubmission({
    required List<Map<String, int>> items,
  }) async {
    return await _remoteDataSource.previewSubmission(items: items);
  }

  @override
  Future<RecentSubmissionModel> createSubmission({
    required String type,
    int? locationId,
    required List<Map<String, dynamic>> items,
    int? customerAddressId,
    String? pickupAddressLine,
    String? pickupLatitude,
    String? pickupLongitude,
    String? pickupNotes,
  }) async {
    return await _remoteDataSource.createSubmission(
      type: type,
      locationId: locationId,
      items: items,
      customerAddressId: customerAddressId,
      pickupAddressLine: pickupAddressLine,
      pickupLatitude: pickupLatitude,
      pickupLongitude: pickupLongitude,
      pickupNotes: pickupNotes,
    );
  }
}