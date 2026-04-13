/// Model representing mobile data payment summary data for success page display.
/// Contains all necessary information to show payment confirmation details.
class MobileDataPaymentSummary {
  final String network;
  final String phoneNumber;
  final String dataPlan;
  final double amount;
  final int pointsUsed;
  final DateTime date;
  final String? reference;

  MobileDataPaymentSummary({
    required this.network,
    required this.phoneNumber,
    required this.dataPlan,
    required this.amount,
    required this.pointsUsed,
    required this.date,
    this.reference,
  });

  /// Factory constructor to create summary from payment data
  factory MobileDataPaymentSummary.fromPaymentData({
    required String network,
    required String phoneNumber,
    required String dataPlan,
    required double amount,
    required int pointsUsed,
    String? reference,
    DateTime? date,
  }) {
    return MobileDataPaymentSummary(
      network: network,
      phoneNumber: phoneNumber,
      dataPlan: dataPlan,
      amount: amount,
      pointsUsed: pointsUsed,
      date: date ?? DateTime.now(),
      reference: reference,
    );
  }
}