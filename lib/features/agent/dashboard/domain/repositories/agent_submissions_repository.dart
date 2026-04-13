import '../../data/models/agent_submission_model.dart';

/// Abstract repository interface for agent submissions operations.
abstract class AgentSubmissionsRepository {
  /// Fetch agent submissions with optional status filter.
  Future<List<AgentSubmissionModel>> getAgentSubmissions({
    int perPage = 15,
    int page = 1,
    String? status,
  });

  /// Get approved submissions only.
  Future<List<AgentSubmissionModel>> getApprovedSubmissions({
    int perPage = 15,
    int page = 1,
  });

  /// Calculate total confirmed points from approved submissions.
  Future<int> getTotalConfirmedPoints();
}

