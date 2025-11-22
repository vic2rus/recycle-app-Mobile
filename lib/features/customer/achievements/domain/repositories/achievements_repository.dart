import 'package:recycler_app_mobile/features/customer/home/data/models/achievement_model.dart';

/// Repository interface for managing achievements data.
abstract class AchievementsRepository {
  /// Fetches list of achievements.
  Future<List<AchievementModel>> getAchievements();
}

