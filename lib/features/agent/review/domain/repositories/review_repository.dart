import '../../../dashboard/data/models/agent_submission_model.dart';

/// Abstract repository interface for review operations.
abstract class ReviewRepository {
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

