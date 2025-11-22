import 'package:recycler_app_mobile/features/customer/achievements/data/datasources/achievements_remote_datasource.dart';
import 'package:recycler_app_mobile/features/customer/achievements/domain/repositories/achievements_repository.dart';
import 'package:recycler_app_mobile/features/customer/home/data/models/achievement_model.dart';

/// Implementation of [AchievementsRepository].
class AchievementsRepositoryImpl implements AchievementsRepository {
  final AchievementsRemoteDataSource _remoteDataSource;

  AchievementsRepositoryImpl(this._remoteDataSource);

  @override
  Future<List<AchievementModel>> getAchievements() async {
    return await _remoteDataSource.getAchievements();
  }
}

