/// Model representing cable television bill payment summary data for success page display.
/// Contains necessary information to show payment confirmation details.
class TelevisionPaymentSummary {
  final String provider;
  final String smartcardNumber;
  final String subscriptionPlan;
  final int pointsUsed;
  final DateTime date;
  final String? reference;

  TelevisionPaymentSummary({
    required this.provider,
    required this.smartcardNumber,
    required this.subscriptionPlan,
    required this.pointsUsed,
    required this.date,
    this.reference,
  });

  /// Factory constructor to create summary from payment data
  factory TelevisionPaymentSummary.fromPaymentData({
    required String provider,
    required String smartcardNumber,
    required String subscriptionPlan,
    required int pointsUsed,
    String? reference,
    DateTime? date,
  }) {
    return TelevisionPaymentSummary(
      provider: provider,
      smartcardNumber: smartcardNumber,
      subscriptionPlan: subscriptionPlan,
      pointsUsed: pointsUsed,
      date: date ?? DateTime.now(),
      reference: reference,
    );
  }
}