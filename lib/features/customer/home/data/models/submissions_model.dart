/// Data model for user submission statistics from dashboard API response.
class SubmissionsModel {
  final int totalCount;
  final int approvedCount;
  final int pendingCount;
  final int inReviewCount;
  final int rejectedCount;

  const SubmissionsModel({
    required this.totalCount,
    required this.approvedCount,
    required this.pendingCount,
    required this.inReviewCount,
    required this.rejectedCount,
  });

  /// Create SubmissionsModel from JSON response.
  factory SubmissionsModel.fromJson(Map<String, dynamic> json) {
    return SubmissionsModel(
      totalCount: json['total_count'] ?? 0,
      approvedCount: json['approved_count'] ?? 0,
      pendingCount: json['pending_count'] ?? 0,
      inReviewCount: json['in_review_count'] ?? 0,
      rejectedCount: json['rejected_count'] ?? 0,
    );
  }

  /// Convert SubmissionsModel to JSON format.
  Map<String, dynamic> toJson() {
    return {
      'total_count': totalCount,
      'approved_count': approvedCount,
      'pending_count': pendingCount,
      'in_review_count': inReviewCount,
      'rejected_count': rejectedCount,
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SubmissionsModel &&
        other.totalCount == totalCount &&
        other.approvedCount == approvedCount &&
        other.pendingCount == pendingCount &&
        other.inReviewCount == inReviewCount &&
        other.rejectedCount == rejectedCount;
  }

  @override
  int get hashCode => Object.hash(totalCount, approvedCount, pendingCount, inReviewCount, rejectedCount);

  @override
  String toString() {
    return 'SubmissionsModel(totalCount: $totalCount, approvedCount: $approvedCount, pendingCount: $pendingCount, inReviewCount: $inReviewCount, rejectedCount: $rejectedCount)';
  }
}