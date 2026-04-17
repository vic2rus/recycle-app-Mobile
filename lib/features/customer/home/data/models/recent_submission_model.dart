import 'package:recycler_app_mobile/core/enums/submission_status.dart';

/// Data model for submission item within a submission.
class SubmissionItem {
  final int id;
  final int submissionId;
  final int materialId;
  final int quantity;
  final int bundleQuantity;
  final int pointsPerUnit;
  final int computedPoints;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;
  final Material material;

  const SubmissionItem({
    required this.id,
    required this.submissionId,
    required this.materialId,
    required this.quantity,
    required this.bundleQuantity,
    required this.pointsPerUnit,
    required this.computedPoints,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
    required this.material,
  });

  factory SubmissionItem.fromJson(Map<String, dynamic> json) {
    return SubmissionItem(
      id: (json['id'] as num?)?.toInt() ?? 0,
      submissionId: (json['submission_id'] as num?)?.toInt() ?? 0,
      materialId: (json['material_id'] as num?)?.toInt() ?? 0,
      quantity: (json['quantity'] as num?)?.toInt() ?? 0,
      bundleQuantity: (json['bundle_quantity'] as num?)?.toInt() ?? 0,
      pointsPerUnit: (json['points_per_unit'] as num?)?.toInt() ?? 0,
      computedPoints: (json['computed_points'] as num?)?.toInt() ?? 0,
      notes: json['notes'],
      createdAt: DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(json['updated_at'] ?? '') ?? DateTime.now(),
      material: Material.fromJson(json['material'] ?? {}),
    );
  }

  /// Convert SubmissionItem to JSON format.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'submission_id': submissionId,
      'material_id': materialId,
      'quantity': quantity,
      'bundle_quantity': bundleQuantity,
      'points_per_unit': pointsPerUnit,
      'computed_points': computedPoints,
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'material': material.toJson(),
    };
  }
}

/// Data model for material information.
class Material {
  final int id;
  final String name;
  final bool isActive;
  final int currentPointsPerUnit;
  final int currentBundleQuantity;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Material({
    required this.id,
    required this.name,
    required this.isActive,
    required this.currentPointsPerUnit,
    required this.currentBundleQuantity,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Material.fromJson(Map<String, dynamic> json) {
    final dynamic activeRaw = json['is_active'];
    final bool isActive = activeRaw is bool
        ? activeRaw
        : (activeRaw is num ? activeRaw != 0 : false);

    return Material(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      isActive: isActive,
      currentPointsPerUnit: (json['current_points_per_unit'] as num?)?.toInt() ?? 0,
      currentBundleQuantity: (json['current_bundle_quantity'] as num?)?.toInt() ?? 0,
      createdAt: DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(json['updated_at'] ?? '') ?? DateTime.now(),
    );
  }

  /// Convert Material to JSON format.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'is_active': isActive,
      'current_points_per_unit': currentPointsPerUnit,
      'current_bundle_quantity': currentBundleQuantity,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}

/// Data model for individual submission in recent submissions list.
class RecentSubmissionModel {
  final int id;
  final int userId;
  final SubmissionStatus status;
  final DateTime? approvedAt;
  final DateTime? rejectedAt;
  final String? rejectionReason;
  final String dropoffId;
  final int locationId;
  final String? locationName;
  final int? reviewedByAgentId;
  final DateTime? reviewStartedAt;
  final DateTime? reviewTakenOverAt;
  final String? imagePath;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int itemsCount;
  final List<SubmissionItem> items;

  const RecentSubmissionModel({
    required this.id,
    required this.userId,
    required this.status,
    this.approvedAt,
    this.rejectedAt,
    this.rejectionReason,
    required this.dropoffId,
    required this.locationId,
    this.locationName,
    this.reviewedByAgentId,
    this.reviewStartedAt,
    this.reviewTakenOverAt,
    this.imagePath,
    required this.createdAt,
    required this.updatedAt,
    required this.itemsCount,
    required this.items,
  });

  /// Create RecentSubmissionModel from JSON response.
  factory RecentSubmissionModel.fromJson(Map<String, dynamic> json) {
    final dynamic locNode = json['location'];
    final String? derivedLocationName =
        (locNode is Map<String, dynamic> ? locNode['name'] as String? : null) ??
        (json['location_name'] as String?);

    return RecentSubmissionModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      userId: (json['user_id'] as num?)?.toInt() ?? 0,
      status: SubmissionStatus.fromApi(json['status'] as String?),
      approvedAt: json['approved_at'] != null ? DateTime.tryParse(json['approved_at']) : null,
      rejectedAt: json['rejected_at'] != null ? DateTime.tryParse(json['rejected_at']) : null,
      rejectionReason: json['rejection_reason'],
      dropoffId: json['dropoff_id'] ?? '',
      locationId: (json['location_id'] as num?)?.toInt() ?? 0,
      locationName: derivedLocationName,
      reviewedByAgentId: json['reviewed_by_agent_id'],
      reviewStartedAt: json['review_started_at'] != null ? DateTime.tryParse(json['review_started_at']) : null,
      reviewTakenOverAt: json['review_taken_over_at'] != null ? DateTime.tryParse(json['review_taken_over_at']) : null,
      imagePath: json['image_path'],
      createdAt: DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(json['updated_at'] ?? '') ?? DateTime.now(),
      itemsCount: (json['items_count'] as num?)?.toInt() ?? 0,
      items: (json['items'] as List<dynamic>?)
          ?.map((item) => SubmissionItem.fromJson(item as Map<String, dynamic>))
          .toList() ?? [],
    );
  }

  /// Get total points earned from all items in this submission.
  int get totalPointsEarned {
    return items.fold(0, (sum, item) => sum + item.computedPoints);
  }

  /// Get primary material name (first item's material or combined if multiple).
  String get primaryMaterialName {
    if (items.isEmpty) return 'Unknown Material';
    if (items.length == 1) return items.first.material.name;
    
    // If multiple materials, show count
    final uniqueMaterials = items.map((item) => item.material.name).toSet();
    if (uniqueMaterials.length == 1) {
      return uniqueMaterials.first;
    }
    return '${uniqueMaterials.length} Materials';
  }

  /// Get display name for submission.
  String get displayName {
    if (items.isEmpty) return 'Item Recycled';
    if (items.length == 1) {
      return '${items.first.material.name} Recycled';
    }
    return 'Mixed Materials Recycled';
  }

  /// Get icon path for submission type based on primary material.
  String get iconPath {
    if (items.isEmpty) return 'assets/images/submissions/plastic.svg';
    
    final primaryMaterial = items.first.material.name.toLowerCase();
    switch (primaryMaterial) {
      case 'plastic':
        return 'assets/images/submissions/plastic.svg';
      case 'paper':
        return 'assets/images/submissions/paper.svg';
      case 'glass':
        return 'assets/images/submissions/glass.svg';
      case 'metal':
        return 'assets/images/submissions/metal.svg';
      case 'electronic':
        return 'assets/images/submissions/electronic.svg';
      default:
        return 'assets/images/submissions/plastic.svg';
    }
  }

  /// Get total units/quantity from all items.
  int get totalUnits {
    return items.fold(0, (sum, item) => sum + item.quantity);
  }

  /// Convert RecentSubmissionModel to JSON format.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'status': status.apiValue,
      'approved_at': approvedAt?.toIso8601String(),
      'rejected_at': rejectedAt?.toIso8601String(),
      'rejection_reason': rejectionReason,
      'dropoff_id': dropoffId,
      'location_id': locationId,
      'location_name': locationName,
      'reviewed_by_agent_id': reviewedByAgentId,
      'review_started_at': reviewStartedAt?.toIso8601String(),
      'review_taken_over_at': reviewTakenOverAt?.toIso8601String(),
      'image_path': imagePath,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'items_count': itemsCount,
      'items': items.map((item) => item.toJson()).toList(),
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is RecentSubmissionModel &&
        other.id == id &&
        other.userId == userId &&
        other.status == status &&
        other.dropoffId == dropoffId &&
        other.createdAt == createdAt;
  }

  @override
  int get hashCode {
    return Object.hash(id, userId, status, dropoffId, createdAt);
  }
}