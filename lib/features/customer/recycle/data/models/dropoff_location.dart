class DropoffLocation {
  final int id;
  final String name;
  final String? address;
  final String? latitude;
  final String? longitude;
  // Add grouping context
  final String? stateName;
  final String? lgaName;

  const DropoffLocation({
    required this.id,
    required this.name,
    this.address,
    this.latitude,
    this.longitude,
    this.stateName,
    this.lgaName,
  });

  factory DropoffLocation.fromJson(Map<String, dynamic> json) {
    return DropoffLocation(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String? ?? 'Unknown',
      address: json['address'] as String?,
      latitude: json['latitude']?.toString(),
      longitude: json['longitude']?.toString(),
      stateName: (json['state_name'] as String?) ??
          (json['state'] is Map<String, dynamic> ? (json['state']['name'] as String?) : null),
      lgaName: (json['lga_name'] as String?) ??
          (json['lga'] is Map<String, dynamic> ? (json['lga']['name'] as String?) : null),
    );
  }

  factory DropoffLocation.fromJsonWithContext(
    Map<String, dynamic> json, {
    String? stateName,
    String? lgaName,
  }) {
    final base = DropoffLocation.fromJson(json);
    return DropoffLocation(
      id: base.id,
      name: base.name,
      address: base.address,
      latitude: base.latitude,
      longitude: base.longitude,
      stateName: stateName ?? base.stateName,
      lgaName: lgaName ?? base.lgaName,
    );
  }
}