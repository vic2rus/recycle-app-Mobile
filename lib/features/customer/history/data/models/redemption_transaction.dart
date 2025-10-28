class RedemptionTransaction {
  final String itemName;
  final num amount;
  final int points;
  final DateTime date;
  final String? code;
  final String? status;
  final String? type;
  final String? accountName;
  final String? bankName;

  const RedemptionTransaction({
    required this.itemName,
    required this.amount,
    required this.points,
    required this.date,
    this.code,
    this.status,
    this.type,
    this.accountName,
    this.bankName,
  });

  factory RedemptionTransaction.fromJson(Map<String, dynamic> json) {
    final dynamic amountDyn = json['amount'];
    num parsedAmount;
    if (amountDyn is int || amountDyn is double) {
      parsedAmount = amountDyn as num;
    } else if (amountDyn is String) {
      parsedAmount = num.tryParse(amountDyn) ?? 0;
    } else {
      parsedAmount = 0;
    }

    final String rawDate = json['date'] ?? json['created_at'] ?? '';
    final DateTime parsedDate = DateTime.tryParse(rawDate) ?? DateTime.now();

    // Beneficiary code is provided by API as 'code'; fall back to common keys if missing.
    String? code = (json['code']?.toString().trim().isNotEmpty == true)
        ? json['code'].toString().trim()
        : null;
    if (code == null) {
      String? pick(Map<String, dynamic> m, List<String> keys) {
        for (final k in keys) {
          final v = m[k];
          if (v is String && v.trim().isNotEmpty) return v.trim();
        }
        return null;
      }

      code = pick(json, const [
        'phone',
        'phone_number',
        'msisdn',
        'meter',
        'meter_number',
        'account_number',
        'service_account',
        'iuc',
        'iuc_number',
        'smartcard',
        'smartcard_number',
        'decoder',
        'beneficiary'
      ]);
      if (code == null) {
        for (final nk in const [
          'details',
          'metadata',
          'meta',
          'extra',
          'data'
        ]) {
          final node = json[nk];
          if (node is Map<String, dynamic>) {
            code = pick(node, const [
              'phone',
              'phone_number',
              'msisdn',
              'meter',
              'meter_number',
              'account_number',
              'service_account',
              'iuc',
              'iuc_number',
              'smartcard',
              'smartcard_number',
              'decoder',
              'beneficiary'
            ]);
            if (code != null) break;
          }
        }
      }
    }

    final String? status = json['status']?.toString();
    final String? type = json['type']?.toString();
    final String? accountName =
        (json['account_name'] ?? json['full_name'])?.toString();
    final String? bankName = json['bank_name']?.toString();

    return RedemptionTransaction(
      itemName: json['item_name'] ?? json['name'] ?? 'Transaction',
      amount: parsedAmount,
      points: (json['points'] is int)
          ? json['points'] as int
          : int.tryParse('${json['points']}') ?? 0,
      date: parsedDate,
      code: code,
      status: status,
      type: type,
      accountName: accountName,
      bankName: bankName,
    );
  }

  /// Map item name to a best-effort logo asset.
  String get logoAsset => inferLogoAsset(itemName);

  static String inferLogoAsset(String name) {
    final n = name.toLowerCase();

    // Telcos (explicit logos)
    if (n.contains('mtn')) return 'assets/images/redemption/mtn.png';
    if (n.contains('airtel')) return 'assets/images/redemption/airtel.png';
    if (n.contains('glo')) return 'assets/images/redemption/glo.png';
    if (n.contains('9mobile') ||
        n.contains('9 mobile') ||
        n.contains('etisalat') ||
        n.contains('nine mobile')) {
      return 'assets/images/redemption/9_mobile.png';
    }

    // Cable TV
    if (n.contains('dstv') ||
        n.contains('gotv') ||
        n.contains('cable') ||
        n.contains('television')) {
      return 'assets/images/redemption/television.png';
    }

    // Electricity (common DISCO aliases)
    const discos = [
      'electricity',
      'ekedc',
      'ikedc',
      'ibedc',
      'aedc',
      'bedc',
      'jedc',
      'eedc',
      'port harcourt',
      'phcn',
      'disco'
    ];
    if (discos.any((d) => n.contains(d))) {
      return 'assets/images/redemption/electricity.png';
    }

    // Bank withdrawal / transfer hints
    if (n.contains('withdraw') ||
        n.contains('transfer') ||
        n.contains('bank')) {
      return 'assets/images/home/withdraw.svg';
    }

    // Generic categories
    if (n.contains('data')) return 'assets/images/redemption/data.png';
    if (n.contains('airtime')) return 'assets/images/redemption/airtime.png';

    // Fallback
    return 'assets/images/redemption/telco.png';
  }

  /// Basic date format: Sep 19, 2024 (no intl dependency)
  static String formatLongDate(DateTime dt) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    final m = months[dt.month - 1];
    return '$m ${dt.day}, ${dt.year}';
  }

  /// Map API `type` to purchase title shown in the ticket header.
  static String purchaseTitleForType(String? type) {
    final t = type?.toLowerCase() ?? '';
    if (t.contains('airtime')) {
      return 'Airtime Purchase';
    }
    if (t.contains('data')) {
      return 'Data Purchase';
    }
    if (t.contains('electric') || t.contains('power')) {
      return 'Electricity Purchase';
    }
    if (t.contains('television') || t.contains('cable') || t.contains('tv')) {
      return 'Television Purchase';
    }
    return 'Redemption Details';
  }

  /// Map API `type` to beneficiary code label.
  static String? codeLabelForType(String? type) {
    final t = type?.toLowerCase() ?? '';
    if (t.contains('airtime') || t.contains('data')) return 'Phone Number';
    if (t.contains('electric') || t.contains('power')) return 'Meter Number';
    if (t.contains('television') || t.contains('cable') || t.contains('tv')) {
      return 'IUC Number';
    }
    return null;
  }

  static String? inferCodeLabelFromItem(String name) {
    final n = name.toLowerCase();
    // Television
    if (n.contains('dstv') ||
        n.contains('gotv') ||
        n.contains('cable') ||
        n.contains('television')) {
      return 'IUC Number';
    }
    // Electricity
    const discos = [
      'electricity',
      'ekedc',
      'ikedc',
      'ibedc',
      'aedc',
      'bedc',
      'jedc',
      'eedc',
      'port harcourt',
      'phcn',
      'disco'
    ];
    if (discos.any((d) => n.contains(d))) {
      return 'Meter Number';
    }
    // Airtime/Data (telcos)
    if (n.contains('airtime') ||
        n.contains('data') ||
        n.contains('mtn') ||
        n.contains('glo') ||
        n.contains('airtel') ||
        n.contains('9mobile') ||
        n.contains('etisalat')) {
      return 'Phone Number';
    }
    return null; // For other categories, omit extra field
  }
}
