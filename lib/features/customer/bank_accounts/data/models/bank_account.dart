class BankAccount {
  final int? id;
  final String bankName;
  final String bankCode;
  final String accountNumber;
  final String accountName;
  final String? accountMasked;
  final bool isDefault;
  final DateTime? createdAt;

  BankAccount({
    this.id,
    required this.bankName,
    required this.bankCode,
    required this.accountNumber,
    required this.accountName,
    this.accountMasked,
    this.isDefault = false,
    this.createdAt,
  });

  factory BankAccount.fromJson(Map<String, dynamic> json) {
    DateTime? created;
    final createdRaw = json['created_at'];
    if (createdRaw is String && createdRaw.isNotEmpty) {
      try {
        created = DateTime.parse(createdRaw);
      } catch (_) {
        created = null;
      }
    }
    return BankAccount(
      id: json['id'] is int ? json['id'] as int : int.tryParse(json['id']?.toString() ?? ''),
      bankName: json['bank_name']?.toString() ?? '',
      bankCode: json['bank_code']?.toString() ?? json['code']?.toString() ?? '',
      accountNumber: json['account_number']?.toString() ?? '',
      accountName: json['account_name']?.toString() ?? '',
      accountMasked: json['account_masked']?.toString(),
      isDefault: (json['is_default'] is bool)
          ? json['is_default'] as bool
          : (json['is_default']?.toString() == '1'),
      createdAt: created,
    );
  }
}