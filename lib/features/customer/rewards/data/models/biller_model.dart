class Biller {
  final int? id;
  final String name;
  final String? shortName;
  final String billerCode;
  final String? countryCode;
  final String? logo;
  final String? description;

  Biller({
    required this.id,
    required this.name,
    required this.shortName,
    required this.billerCode,
    required this.countryCode,
    required this.logo,
    required this.description,
  });

  factory Biller.fromJson(Map<String, dynamic> json) {
    return Biller(
      id: _toInt(json['id']),
      name: (json['name'] ?? json['biller_name'] ?? '').toString(),
      shortName: (json['short_name'] ?? json['shortName'])?.toString(),
      billerCode: (json['biller_code'] ?? json['code'] ?? '').toString(),
      countryCode: (json['country_code'] ?? json['countryCode'])?.toString(),
      logo: (json['logo'] ?? json['imageUrl'] ?? json['icon'])?.toString(),
      description: (json['description'] ?? json['desc'])?.toString(),
    );
  }

  static int? _toInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is String) {
      return int.tryParse(value);
    }
    return null;
  }
}