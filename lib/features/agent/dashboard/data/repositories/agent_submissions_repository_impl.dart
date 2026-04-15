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
    // Paginate through all approved submissions to produce an accurate total.
    // A fixed cap would silently under-count agents with many approvals.
    int total = 0;
    int page = 1;
    const perPage = 100;

    while (true) {
      final batch = await getApprovedSubmissions(perPage: perPage, page: page);
      for (final submission in batch) {
        total += submission.proposedTotalPoints;
      }
      if (batch.length < perPage) break;
      page++;
    }

    return total;
  }
}

