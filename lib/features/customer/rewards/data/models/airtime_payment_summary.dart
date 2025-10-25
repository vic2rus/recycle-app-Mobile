/// Model representing airtime payment summary data for success page display.
/// Contains all necessary information to show payment confirmation details.
class AirtimePaymentSummary {
  final String network;
  final String phoneNumber;
  final double amount;
  final int pointsUsed;
  final DateTime date;
  final String? reference;

  AirtimePaymentSummary({
    required this.network,
    required this.phoneNumber,
    required this.amount,
    required this.pointsUsed,
    required this.date,
    this.reference,
  });

  /// Factory constructor to create summary from payment data
  factory AirtimePaymentSummary.fromPaymentData({
    required String network,
    required String phoneNumber,
    required double amount,
    required int pointsUsed,
    String? reference,
    DateTime? date,
  }) {
    return AirtimePaymentSummary(
      network: network,
      phoneNumber: phoneNumber,
      amount: amount,
      pointsUsed: pointsUsed,
      date: date ?? DateTime.now(),
      reference: reference,
    );
  }
}