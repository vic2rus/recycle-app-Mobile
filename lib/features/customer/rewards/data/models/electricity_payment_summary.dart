/// Model representing electricity bill payment summary data for success page display.
/// Contains all necessary information to show payment confirmation details.
class ElectricityPaymentSummary {
  final String provider;
  final String meterNumber;
  final double amount;
  final int pointsUsed;
  final DateTime date;
  final String? reference;

  ElectricityPaymentSummary({
    required this.provider,
    required this.meterNumber,
    required this.amount,
    required this.pointsUsed,
    required this.date,
    this.reference,
  });

  /// Factory constructor to create summary from payment data
  factory ElectricityPaymentSummary.fromPaymentData({
    required String provider,
    required String meterNumber,
    required double amount,
    required int pointsUsed,
    String? reference,
    DateTime? date,
  }) {
    return ElectricityPaymentSummary(
      provider: provider,
      meterNumber: meterNumber,
      amount: amount,
      pointsUsed: pointsUsed,
      date: date ?? DateTime.now(),
      reference: reference,
    );
  }
}