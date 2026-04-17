import 'package:recycler_app_mobile/core/enums/submission_status.dart';

/// Data model for material information in submission items.
class SubmissionMaterial {
  final int id;
  final String name;

  const SubmissionMaterial({
    required this.id,
    required this.name,
  });

  /// Create SubmissionMaterial from JSON response.
  factory SubmissionMaterial.fromJson(Map<String, dynamic> json) {
    return SubmissionMaterial(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
    );
  }

  /// Convert SubmissionMaterial to JSON format.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
    };
  }
}

/// Data model for individual item in agent submission.
class SubmissionItem {
  final int id;
  final int materialId;
  final int quantity;
  final int bundleQuantity;
  final int pointsPerUnit;
  final int computedPoints;
  final String? imageUrl;
  final String? notes;
  final SubmissionMaterial material;

  const SubmissionItem({
    required this.id,
    required this.materialId,
    required this.quantity,
    required this.bundleQuantity,
    required this.pointsPerUnit,
    required this.computedPoints,
    this.imageUrl,
    this.notes,
    required this.material,
  });

  /// Create SubmissionItem from JSON response.
  factory SubmissionItem.fromJson(Map<String, dynamic> json) {
    return SubmissionItem(
      id: json['id'] ?? 0,
      materialId: json['material_id'] ?? 0,
      quantity: json['quantity'] ?? 0,
      bundleQuantity: json['bundle_quantity'] ?? 0,
      pointsPerUnit: json['points_per_unit'] ?? 0,
      computedPoints: json['computed_points'] ?? 0,
      imageUrl: json['image_url'],
      notes: json['notes'],
      material: SubmissionMaterial.fromJson(json['material'] ?? {}),
    );
  }

  /// Convert SubmissionItem to JSON format.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'material_id': materialId,
      'quantity': quantity,
      'bundle_quantity': bundleQuantity,
      'points_per_unit': pointsPerUnit,
      'computed_points': computedPoints,
      'image_url': imageUrl,
      'notes': notes,
      'material': material.toJson(),
    };
  }
}

/// Data model for location information in agent submissions.
class SubmissionLocation {
  final int id;
  final String name;
  final String address;
  final String latitude;
  final String longitude;
  final int stateId;
  final int lgaId;

  const SubmissionLocation({
    required this.id,
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.stateId,
    required this.lgaId,
  });

  /// Create SubmissionLocation from JSON response.
  factory SubmissionLocation.fromJson(Map<String, dynamic> json) {
    return SubmissionLocation(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      address: json['address'] ?? '',
      latitude: json['latitude']?.toString() ?? '0',
      longitude: json['longitude']?.toString() ?? '0',
      stateId: json['state_id'] ?? 0,
      lgaId: json['lga_id'] ?? 0,
    );
  }

  /// Convert SubmissionLocation to JSON format.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      'state_id': stateId,
      'lga_id': lgaId,
    };
  }
}

/// Data model for pickup location in agent submissions.
class PickupLocation {
  final String addressLine;
  final String latitude;
  final String longitude;
  final String? notes;
  final int? customerAddressId;
  final String address;

  const PickupLocation({
    required this.addressLine,
    required this.latitude,
    required this.longitude,
    this.notes,
    this.customerAddressId,
    required this.address,
  });

  /// Create PickupLocation from JSON response.
  factory PickupLocation.fromJson(Map<String, dynamic> json) {
    return PickupLocation(
      addressLine: json['address_line'] ?? '',
      latitude: json['latitude']?.toString() ?? '0',
      longitude: json['longitude']?.toString() ?? '0',
      notes: json['notes'],
      customerAddressId: json['customer_address_id'],
      address: json['address'] ?? '',
    );
  }

  /// Convert PickupLocation to JSON format.
  Map<String, dynamic> toJson() {
    return {
      'address_line': addressLine,
      'latitude': latitude,
      'longitude': longitude,
      if (notes != null) 'notes': notes,
      if (customerAddressId != null) 'customer_address_id': customerAddressId,
      'address': address,
    };
  }
}

/// Data model for customer information in agent submissions.
class SubmissionCustomer {
  final int id;
  final String firstName;
  final String lastName;

  const SubmissionCustomer({
    required this.id,
    required this.firstName,
    required this.lastName,
  });

  /// Create SubmissionCustomer from JSON response.
  factory SubmissionCustomer.fromJson(Map<String, dynamic> json) {
    return SubmissionCustomer(
      id: json['id'] ?? 0,
      firstName: json['first_name'] ?? '',
      lastName: json['last_name'] ?? '',
    );
  }

  /// Convert SubmissionCustomer to JSON format.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'first_name': firstName,
      'last_name': lastName,
    };
  }

  /// Get full name of customer.
  String get fullName => '$firstName $lastName';
}

/// Data model for agent submission from API.
class AgentSubmissionModel {
  final int id;
  final String dropoffId;
  final SubmissionStatus status;
  final DateTime createdAt;
  final int itemsCount;
  final int proposedTotalPoints;
  final int? cappedTotalPoints;
  final SubmissionCustomer customer;
  final String? imagePath;
  final SubmissionLocation? location;
  final List<SubmissionItem>? items;
  final String type; // "dropoff" or "pickup"
  final PickupLocation? pickupLocation;
  final String? pickupAddressLine;
  final String? pickupLatitude;
  final String? pickupLongitude;
  final String? pickupNotes;
  final int? assignedAgentId;
  final String? assignedAgentName;

  const AgentSubmissionModel({
    required this.id,
    required this.dropoffId,
    required this.status,
    required this.createdAt,
    required this.itemsCount,
    required this.proposedTotalPoints,
    this.cappedTotalPoints,
    required this.customer,
    this.imagePath,
    this.location,
    this.items,
    this.type = 'dropoff', // Default to dropoff for backward compatibility
    this.pickupLocation,
    this.pickupAddressLine,
    this.pickupLatitude,
    this.pickupLongitude,
    this.pickupNotes,
    this.assignedAgentId,
    this.assignedAgentName,
  });

  /// Extract agent full name from reviewed_by_agent or reviewing_agent object.
  static String? _extractAgentNameFromObject(dynamic agentObject) {
    if (agentObject == null || agentObject is! Map<String, dynamic>) {
      return null;
    }
    final firstName = agentObject['first_name']?.toString() ?? '';
    final lastName = agentObject['last_name']?.toString() ?? '';
    if (firstName.isEmpty && lastName.isEmpty) {
      return null;
    }
    return '$firstName $lastName'.trim();
  }

  /// Create AgentSubmissionModel from JSON response.
  factory AgentSubmissionModel.fromJson(Map<String, dynamic> json) {
    return AgentSubmissionModel(
      id: json['id'] ?? 0,
      dropoffId: json['dropoff_id'] ?? '',
      status: SubmissionStatus.fromApi(json['status'] as String?),
      createdAt: DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
      itemsCount: json['items_count'] ?? 0,
      proposedTotalPoints: json['proposed_total_points'] ?? 0,
      cappedTotalPoints: json['capped_total_points'],
      customer: SubmissionCustomer.fromJson(json['customer'] ?? {}),
      imagePath: json['image_path'],
      location: json['location'] != null 
          ? SubmissionLocation.fromJson(json['location'] as Map<String, dynamic>)
          : null,
      items: json['items'] != null
          ? (json['items'] as List<dynamic>)
              .map((item) => SubmissionItem.fromJson(item as Map<String, dynamic>))
              .toList()
          : null,
      type: json['type'] ?? 'dropoff',
      pickupLocation: json['pickup_location'] != null
          ? PickupLocation.fromJson(json['pickup_location'] as Map<String, dynamic>)
          : null,
      pickupAddressLine: json['pickup_address_line'],
      pickupLatitude: json['pickup_latitude']?.toString(),
      pickupLongitude: json['pickup_longitude']?.toString(),
      pickupNotes: json['pickup_notes'],
      assignedAgentId: json['assigned_agent_id'] ?? json['agent_id'] ?? json['reviewed_by_agent_id'],
      assignedAgentName: json['assigned_agent_name'] ?? 
          json['agent_name'] ?? 
          _extractAgentNameFromObject(json['reviewed_by_agent']) ??
          _extractAgentNameFromObject(json['reviewing_agent']),
    );
  }

  /// Convert AgentSubmissionModel to JSON format.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'dropoff_id': dropoffId,
      'status': status.apiValue,
      'created_at': createdAt.toIso8601String(),
      'items_count': itemsCount,
      'proposed_total_points': proposedTotalPoints,
      'capped_total_points': cappedTotalPoints,
      'customer': customer.toJson(),
      'image_path': imagePath,
      if (location != null) 'location': location!.toJson(),
      if (items != null) 'items': items!.map((item) => item.toJson()).toList(),
      'type': type,
      if (pickupLocation != null) 'pickup_location': pickupLocation!.toJson(),
      if (pickupAddressLine != null) 'pickup_address_line': pickupAddressLine,
      if (pickupLatitude != null) 'pickup_latitude': pickupLatitude,
      if (pickupLongitude != null) 'pickup_longitude': pickupLongitude,
      if (pickupNotes != null) 'pickup_notes': pickupNotes,
      if (assignedAgentId != null) 'assigned_agent_id': assignedAgentId,
      if (assignedAgentName != null) 'assigned_agent_name': assignedAgentName,
    };
  }

  /// Get display points (capped if available, otherwise proposed).
  int get displayPoints => cappedTotalPoints ?? proposedTotalPoints;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AgentSubmissionModel &&
        other.id == id &&
        other.dropoffId == dropoffId &&
        other.status == status;
  }

  @override
  int get hashCode {
    return Object.hash(id, dropoffId, status);
  }
}

