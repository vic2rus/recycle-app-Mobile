import '../../domain/repositories/agent_submissions_repository.dart';
import '../datasources/agent_submissions_remote_datasource.dart';
import '../models/agent_submission_model.dart';

/// Concrete implementation of AgentSubmissionsRepository that coordinates data sources.
class AgentSubmissionsRepositoryImpl implements AgentSubmissionsRepository {
  final AgentSubmissionsRemoteDataSource _remoteDataSource;

  const AgentSubmissionsRepositoryImpl(this._remoteDataSource);

  @override
  Future<List<AgentSubmissionModel>> getAgentSubmissions({
    int perPage = 15,
    int page = 1,
    String? status,
  }) async {
    return await _remoteDataSource.getAgentSubmissions(
      perPage: perPage,
      page: page,
      status: status,
    );
  }

  @override
  Future<List<AgentSubmissionModel>> getApprovedSubmissions({
    int perPage = 15,
    int page = 1,
  }) async {
    return await _remoteDataSource.getAgentSubmissions(
      perPage: perPage,
      page: page,
      status: 'approved',
    );
  }

  @override
  Future<int> getTotalConfirmedPoints() async {
    // Fetch all approved submissions to calculate total
    final approvedSubmissions = await getApprovedSubmissions(
      perPage: 100, // Fetch enough to get accurate total
      page: 1,
    );

    // Sum up proposed_total_points from all approved submissions
    return approvedSubmissions.fold<int>(
      0,
      (sum, submission) => sum + submission.proposedTotalPoints,
    );
  }
}

