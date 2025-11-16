import '../../../../../core/network/api_client.dart';
import '../../../../../core/network/api_endpoints.dart';
import '../models/agent_submission_model.dart';

/// Abstract interface for agent submissions remote data operations.
abstract class AgentSubmissionsRemoteDataSource {
  /// Fetch agent submissions with optional status filter.
  Future<List<AgentSubmissionModel>> getAgentSubmissions({
    int perPage = 15,
    int page = 1,
    String? status,
  });
}

/// Concrete implementation of AgentSubmissionsRemoteDataSource using ApiClient for HTTP operations.
class AgentSubmissionsRemoteDataSourceImpl implements AgentSubmissionsRemoteDataSource {
  final ApiClient _apiClient;

  const AgentSubmissionsRemoteDataSourceImpl(this._apiClient);

  @override
  Future<List<AgentSubmissionModel>> getAgentSubmissions({
    int perPage = 15,
    int page = 1,
    String? status,
  }) async {
    try {
      final queryParameters = <String, dynamic>{
        'per_page': perPage,
        'page': page,
        'include_items': true, // Include items and location data
      };
      
      if (status != null && status.isNotEmpty) {
        queryParameters['status'] = status;
      }

      final response = await _apiClient.get(
        ApiEndpoints.agentSubmissions,
        queryParameters: queryParameters,
      );

      // Handle paginated response structure: { data: { data: [ ... ] } }
      final dynamic dataNode = response['data'];
      final List<dynamic> items = dataNode is List
          ? dataNode
          : (dataNode is Map<String, dynamic>
              ? (dataNode['data'] as List<dynamic>? ??
                  dataNode['items'] as List<dynamic>? ??
                  dataNode['submissions'] as List<dynamic>? ??
                  [])
              : []);

      return items
          .map((submission) => AgentSubmissionModel.fromJson(submission as Map<String, dynamic>))
          .toList();
    } catch (e) {
      rethrow;
    }
  }
}

