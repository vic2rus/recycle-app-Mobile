/// Data model for achievement information from API response.
class AchievementModel {
  final int id;
  final String name;
  final String description;
  final int submissionsRequired;
  final String? unlockedAt;

  const AchievementModel({
    required this.id,
    required this.name,
    required this.description,
    required this.submissionsRequired,
    this.unlockedAt,
  });

  /// Create AchievementModel from JSON response.
  factory AchievementModel.fromJson(Map<String, dynamic> json) {
    return AchievementModel(
      id: json['id'] as int,
      name: json['name'] as String,
      description: json['description'] as String,
      submissionsRequired: json['submissions_required'] as int,
      unlockedAt: json['unlocked_at'] as String?,
    );
  }

  /// Convert AchievementModel to JSON format.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'submissions_required': submissionsRequired,
      'unlocked_at': unlockedAt,
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AchievementModel &&
        other.id == id &&
        other.name == name &&
        other.description == description &&
        other.submissionsRequired == submissionsRequired &&
        other.unlockedAt == unlockedAt;
  }

  @override
  int get hashCode {
    return Object.hash(
      id,
      name,
      description,
      submissionsRequired,
      unlockedAt,
    );
  }

  @override
  String toString() {
    return 'AchievementModel(id: $id, name: $name, description: $description, submissionsRequired: $submissionsRequired, unlockedAt: $unlockedAt)';
  }
}