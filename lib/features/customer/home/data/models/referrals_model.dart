/// Data model for user referral statistics from dashboard API response.
class ReferralsModel {
  final int totalCount;
  final int qualifiedCount;

  const ReferralsModel({
    required this.totalCount,
    required this.qualifiedCount,
  });

  /// Create ReferralsModel from JSON response.
  factory ReferralsModel.fromJson(Map<String, dynamic> json) {
    return ReferralsModel(
      totalCount: json['total_count'] ?? 0,
      qualifiedCount: json['qualified_count'] ?? 0,
    );
  }

  /// Convert ReferralsModel to JSON format.
  Map<String, dynamic> toJson() {
    return {
      'total_count': totalCount,
      'qualified_count': qualifiedCount,
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ReferralsModel &&
        other.totalCount == totalCount &&
        other.qualifiedCount == qualifiedCount;
  }

  @override
  int get hashCode => Object.hash(totalCount, qualifiedCount);

  @override
  String toString() {
    return 'ReferralsModel(totalCount: $totalCount, qualifiedCount: $qualifiedCount)';
  }
}