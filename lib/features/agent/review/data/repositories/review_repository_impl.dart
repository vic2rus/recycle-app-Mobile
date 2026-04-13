import '../../../dashboard/data/models/agent_submission_model.dart';
import '../../domain/repositories/review_repository.dart';
import '../datasources/review_remote_datasource.dart';

/// Concrete implementation of ReviewRepository.
class ReviewRepositoryImpl implements ReviewRepository {
  final ReviewRemoteDataSource _remoteDataSource;

  const ReviewRepositoryImpl(this._remoteDataSource);

  @override
  Future<AgentSubmissionModel> lookupSubmission(String dropoffId) async {
    return await _remoteDataSource.lookupSubmission(dropoffId);
  }

  @override
  Future<AgentSubmissionModel> acceptSubmission(int submissionId) async {
    return await _remoteDataSource.acceptSubmission(submissionId);
  }

  @override
  Future<AgentSubmissionModel> hijackSubmission(int submissionId) async {
    return await _remoteDataSource.hijackSubmission(submissionId);
  }

  @override
  Future<AgentSubmissionModel> rejectSubmission(int submissionId, String reason) async {
    return await _remoteDataSource.rejectSubmission(submissionId, reason);
  }

  @override
  Future<AgentSubmissionModel> approveSubmission(int submissionId) async {
    return await _remoteDataSource.approveSubmission(submissionId);
  }

  @override
  Future<void> updateSubmissionItems({
    required int submissionId,
    required List<Map<String, dynamic>> items,
    bool forceTakeover = false,
  }) async {
    return await _remoteDataSource.updateSubmissionItems(
      submissionId: submissionId,
      items: items,
      forceTakeover: forceTakeover,
    );
  }

  @override
  Future<Map<String, dynamic>> generateOtp(int submissionId) async {
    return await _remoteDataSource.generateOtp(submissionId);
  }

  @override
  Future<AgentSubmissionModel> verifyOtp({
    required int submissionId,
    required String otpCode,
  }) async {
    return await _remoteDataSource.verifyOtp(
      submissionId: submissionId,
      otpCode: otpCode,
    );
  }
}

