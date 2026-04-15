import '../../../../../core/network/api_client.dart';
import '../../../../../core/network/api_endpoints.dart';
import '../../../../../core/network/network_exceptions.dart';
import '../../../../agent/dashboard/data/models/agent_submission_model.dart';

/// Abstract interface for review remote data operations.
abstract class ReviewRemoteDataSource {
  /// Lookup submission by dropoff ID.
  Future<AgentSubmissionModel> lookupSubmission(String dropoffId);

  /// Accept submission and assign to agent.
  Future<AgentSubmissionModel> acceptSubmission(int submissionId);

  /// Hijack submission from another agent (when status is pending).
  Future<AgentSubmissionModel> hijackSubmission(int submissionId);

  /// Reject submission (when status is in_review).
  Future<AgentSubmissionModel> rejectSubmission(int submissionId, String reason);

  /// Approve submission (when status is in_review).
  Future<AgentSubmissionModel> approveSubmission(int submissionId);

  /// Update submission items quantities.
  Future<void> updateSubmissionItems({
    required int submissionId,
    required List<Map<String, dynamic>> items,
    bool forceTakeover = false,
  });

  /// Generate OTP for submission confirmation.
  Future<Map<String, dynamic>> generateOtp(int submissionId);

  /// Verify OTP and approve submission.
  Future<AgentSubmissionModel> verifyOtp({
    required int submissionId,
    required String otpCode,
  });
}

/// Concrete implementation of ReviewRemoteDataSource using ApiClient for HTTP operations.
class ReviewRemoteDataSourceImpl implements ReviewRemoteDataSource {
  final ApiClient _apiClient;

  const ReviewRemoteDataSourceImpl(this._apiClient);

  @override
  Future<AgentSubmissionModel> lookupSubmission(String dropoffId) async {
    try {
      final response = await _apiClient.get(
        ApiEndpoints.agentSubmissionsLookup,
        queryParameters: {'dropoff_id': dropoffId},
      );

      // Parse response - the API returns submission in data node
      final submissionData = _requireDataMap(response, 'data');
      return AgentSubmissionModel.fromJson(_transformLookupResponse(submissionData));
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<AgentSubmissionModel> acceptSubmission(int submissionId) async {
    try {
      final response = await _apiClient.post(
        ApiEndpoints.agentSubmissionAccept(submissionId),
      );

      final submissionData = _requireDataMap(response, 'data');
      return AgentSubmissionModel.fromJson(_transformLookupResponse(submissionData));
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<AgentSubmissionModel> hijackSubmission(int submissionId) async {
    try {
      final response = await _apiClient.post(
        ApiEndpoints.agentSubmissionAccept(submissionId),
        data: {'force_takeover': true},
      );

      final submissionData = _requireDataMap(response, 'data');
      return AgentSubmissionModel.fromJson(_transformLookupResponse(submissionData));
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<AgentSubmissionModel> rejectSubmission(int submissionId, String reason) async {
    try {
      final response = await _apiClient.post(
        ApiEndpoints.agentSubmissionReject(submissionId),
        data: {'reason': reason},
      );

      final submissionData = _requireDataMap(response, 'data');
      return AgentSubmissionModel.fromJson(_transformLookupResponse(submissionData));
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<AgentSubmissionModel> approveSubmission(int submissionId) async {
    try {
      final response = await _apiClient.post(
        ApiEndpoints.agentSubmissionApprove(submissionId),
      );

      final submissionData = _requireDataMap(response, 'data');
      return AgentSubmissionModel.fromJson(_transformLookupResponse(submissionData));
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<void> updateSubmissionItems({
    required int submissionId,
    required List<Map<String, dynamic>> items,
    bool forceTakeover = false,
  }) async {
    try {
      await _apiClient.patch(
        ApiEndpoints.agentSubmissionUpdate(submissionId),
        data: {
          'items': items,
          'force_takeover': forceTakeover,
        },
      );
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<Map<String, dynamic>> generateOtp(int submissionId) async {
    try {
      final response = await _apiClient.post(
        ApiEndpoints.agentSubmissionGenerateOtp(submissionId),
      );

      return _requireDataMap(response, 'data');
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<AgentSubmissionModel> verifyOtp({
    required int submissionId,
    required String otpCode,
  }) async {
    try {
      final response = await _apiClient.post(
        ApiEndpoints.agentSubmissionVerifyOtp(submissionId),
        data: {'otp_code': otpCode},
      );

      // The verify-OTP endpoint nests the submission one level deeper than other endpoints.
      final dataNode = _requireDataMap(response, 'data');
      final submissionData = _requireDataMap(dataNode, 'submission');
      return AgentSubmissionModel.fromJson(_transformVerifyResponse(submissionData));
    } catch (e) {
      rethrow;
    }
  }

  /// Safe map extractor — throws a [NetworkException] with a clear message instead
  /// of a bare [TypeError] when the API returns an unexpected shape.
  static Map<String, dynamic> _requireDataMap(
      Map<String, dynamic> response, String key) {
    final value = response[key];
    if (value is Map<String, dynamic>) return value;
    throw NetworkException(
      message: 'Unexpected API response: "$key" is not an object (got ${value.runtimeType}).',
      type: NetworkExceptionType.parsing,
    );
  }

  /// Transform an API submission response to match AgentSubmissionModel structure.
  ///
  /// [useVerifyDefaults]: true for the verify-OTP endpoint whose response omits
  /// cap_applied_total_points and falls back to 0 rather than the cap field.
  Map<String, dynamic> _transformApiResponse(
    Map<String, dynamic> apiData, {
    bool useVerifyDefaults = false,
  }) {
    final location = apiData['location'] is Map<String, dynamic>
        ? apiData['location'] as Map<String, dynamic>
        : null;
    final user = apiData['user'] is Map<String, dynamic>
        ? apiData['user'] as Map<String, dynamic>
        : null;
    final agent = (apiData['reviewed_by_agent'] ??
            apiData['reviewing_agent'] ??
            apiData['agent'] ??
            apiData['assigned_agent']) is Map<String, dynamic>
        ? (apiData['reviewed_by_agent'] ??
            apiData['reviewing_agent'] ??
            apiData['agent'] ??
            apiData['assigned_agent']) as Map<String, dynamic>
        : null;

    Map<String, dynamic>? pickupLocation;
    if (apiData['type'] == 'pickup') {
      pickupLocation = {
        'address_line': apiData['pickup_address_line'] ?? '',
        'latitude': apiData['pickup_latitude'] ?? '0',
        'longitude': apiData['pickup_longitude'] ?? '0',
        'notes': apiData['pickup_notes'],
        'customer_address_id': apiData['customer_address_id'],
        'address': apiData['pickup_address_line'] ?? '',
      };
    }

    return {
      'id': apiData['id'],
      'dropoff_id': apiData['dropoff_id'],
      'status': apiData['status'],
      'created_at': apiData['created_at'],
      'items_count': (apiData['items'] as List?)?.length ?? 0,
      'proposed_total_points': useVerifyDefaults
          ? (apiData['proposed_total_points'] ?? 0)
          : (apiData['proposed_total_points'] ?? apiData['cap_applied_total_points']),
      'capped_total_points':
          useVerifyDefaults ? null : apiData['cap_applied_total_points'],
      'customer': {
        'id': user?['id'] ?? 0,
        'first_name': user?['first_name'] ?? '',
        'last_name': user?['last_name'] ?? '',
      },
      'image_path': apiData['image_path'],
      'location': location,
      'items': apiData['items'],
      'type': apiData['type'] ?? 'dropoff',
      if (pickupLocation != null) 'pickup_location': pickupLocation,
      'assigned_agent_id': apiData['reviewed_by_agent_id'] ??
          agent?['id'] ??
          apiData['assigned_agent_id'] ??
          apiData['agent_id'],
      'assigned_agent_name': agent != null
          ? '${agent['first_name'] ?? ''} ${agent['last_name'] ?? ''}'.trim()
          : apiData['assigned_agent_name'] ?? apiData['agent_name'],
    };
  }

  /// Convenience wrapper for the standard (non-verify) response shape.
  Map<String, dynamic> _transformLookupResponse(Map<String, dynamic> apiData) =>
      _transformApiResponse(apiData);

  /// Convenience wrapper for the verify-OTP response shape.
  Map<String, dynamic> _transformVerifyResponse(Map<String, dynamic> apiData) =>
      _transformApiResponse(apiData, useVerifyDefaults: true);
}

