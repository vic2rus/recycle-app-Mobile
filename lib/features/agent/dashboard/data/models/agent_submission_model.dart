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
  final String status;
  final DateTime createdAt;
  final int itemsCount;
  final int proposedTotalPoints;
  final int? cappedTotalPoints;
  final SubmissionCustomer customer;
  final String? imagePath;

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
  });

  /// Create AgentSubmissionModel from JSON response.
  factory AgentSubmissionModel.fromJson(Map<String, dynamic> json) {
    return AgentSubmissionModel(
      id: json['id'] ?? 0,
      dropoffId: json['dropoff_id'] ?? '',
      status: json['status'] ?? 'pending',
      createdAt: DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
      itemsCount: json['items_count'] ?? 0,
      proposedTotalPoints: json['proposed_total_points'] ?? 0,
      cappedTotalPoints: json['capped_total_points'],
      customer: SubmissionCustomer.fromJson(json['customer'] ?? {}),
      imagePath: json['image_path'],
    );
  }

  /// Convert AgentSubmissionModel to JSON format.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'dropoff_id': dropoffId,
      'status': status,
      'created_at': createdAt.toIso8601String(),
      'items_count': itemsCount,
      'proposed_total_points': proposedTotalPoints,
      'capped_total_points': cappedTotalPoints,
      'customer': customer.toJson(),
      'image_path': imagePath,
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

