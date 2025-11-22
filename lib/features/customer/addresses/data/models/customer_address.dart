/// Data model for customer address
class CustomerAddress {
  final int? id;
  final String addressLine;
  final String latitude;
  final String longitude;
  final String? notes;
  final bool isDefault;

  const CustomerAddress({
    this.id,
    required this.addressLine,
    required this.latitude,
    required this.longitude,
    this.notes,
    this.isDefault = false,
  });

  /// Create CustomerAddress from JSON response
  factory CustomerAddress.fromJson(Map<String, dynamic> json) {
    return CustomerAddress(
      id: json['id'] as int?,
      addressLine: json['address_line']?.toString() ?? '',
      latitude: json['latitude']?.toString() ?? '0',
      longitude: json['longitude']?.toString() ?? '0',
      notes: json['notes']?.toString(),
      isDefault: json['is_default'] == true || json['is_default'] == 1,
    );
  }

  /// Convert CustomerAddress to JSON format
  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'address_line': addressLine,
      'latitude': latitude,
      'longitude': longitude,
      if (notes != null) 'notes': notes,
      'is_default': isDefault,
    };
  }

  /// Create a copy with optional field updates
  CustomerAddress copyWith({
    int? id,
    String? addressLine,
    String? latitude,
    String? longitude,
    String? notes,
    bool? isDefault,
  }) {
    return CustomerAddress(
      id: id ?? this.id,
      addressLine: addressLine ?? this.addressLine,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      notes: notes ?? this.notes,
      isDefault: isDefault ?? this.isDefault,
    );
  }
}

