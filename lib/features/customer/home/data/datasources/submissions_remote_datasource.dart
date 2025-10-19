import '../../../../../core/network/api_client.dart';
import '../../../../../core/network/api_endpoints.dart';
import '../models/recent_submission_model.dart';

/// Abstract interface for submissions remote data operations.
abstract class SubmissionsRemoteDataSource {
  /// Fetch recent submissions for the authenticated customer.
  Future<List<RecentSubmissionModel>> getRecentSubmissions({
    int perPage = 5,
    int page = 1,
    bool includeItems = true,
  });
}

/// Concrete implementation of SubmissionsRemoteDataSource using ApiClient for HTTP operations.
class SubmissionsRemoteDataSourceImpl implements SubmissionsRemoteDataSource {
  final ApiClient _apiClient;

  const SubmissionsRemoteDataSourceImpl(this._apiClient);

  @override
  Future<List<RecentSubmissionModel>> getRecentSubmissions({
    int perPage = 5,
    int page = 1,
    bool includeItems = true,
  }) async {
    try {
      final response = await _apiClient.get(
        ApiEndpoints.customerSubmissions,
        queryParameters: {
          'per_page': perPage,
          'page': page,
          'include_items': includeItems,
        },
      );

      // Handle both shapes: { data: [ ... ] } and { data: { items: [ ... ], meta: { ... } } }
      final dynamic dataNode = response['data'];
      final List<dynamic> items = dataNode is List
          ? dataNode
          : (dataNode is Map<String, dynamic>
              ? (dataNode['items'] as List<dynamic>? ??
                  dataNode['data'] as List<dynamic>? ??
                  dataNode['submissions'] as List<dynamic>? ??
                  [])
              : []);

      return items
          .map((submission) => RecentSubmissionModel.fromJson(submission as Map<String, dynamic>))
          .toList();
    } catch (e) {
      rethrow;
    }
  }
}