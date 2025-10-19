/// Data model for user points information from dashboard API response.
class PointsModel {
  final int totalBalance;
  final int submissionBalance;
  final int referralBalance;

  const PointsModel({
    required this.totalBalance,
    required this.submissionBalance,
    required this.referralBalance,
  });

  /// Create PointsModel from JSON response.
  factory PointsModel.fromJson(Map<String, dynamic> json) {
    return PointsModel(
      totalBalance: json['total_balance'] ?? 0,
      submissionBalance: json['submission_balance'] ?? 0,
      referralBalance: json['referral_balance'] ?? 0,
    );
  }

  /// Convert PointsModel to JSON format.
  Map<String, dynamic> toJson() {
    return {
      'total_balance': totalBalance,
      'submission_balance': submissionBalance,
      'referral_balance': referralBalance,
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PointsModel &&
        other.totalBalance == totalBalance &&
        other.submissionBalance == submissionBalance &&
        other.referralBalance == referralBalance;
  }

  @override
  int get hashCode => Object.hash(totalBalance, submissionBalance, referralBalance);

  @override
  String toString() {
    return 'PointsModel(totalBalance: $totalBalance, submissionBalance: $submissionBalance, referralBalance: $referralBalance)';
  }
}