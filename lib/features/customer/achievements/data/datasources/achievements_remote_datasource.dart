import 'package:recycler_app_mobile/core/network/api_client.dart';
import 'package:recycler_app_mobile/core/network/api_endpoints.dart';
import 'package:recycler_app_mobile/features/customer/home/data/models/achievement_model.dart';

/// Interface for fetching achievements data from remote source.
abstract class AchievementsRemoteDataSource {
  /// Fetches list of achievements for the customer.
  Future<List<AchievementModel>> getAchievements();
}

/// Implementation of [AchievementsRemoteDataSource] using [ApiClient].
class AchievementsRemoteDataSourceImpl implements AchievementsRemoteDataSource {
  final ApiClient _apiClient;

  AchievementsRemoteDataSourceImpl(this._apiClient);

  @override
  Future<List<AchievementModel>> getAchievements() async {
    final response = await _apiClient.get(ApiEndpoints.customerAchievements);

    final data = response['data'] as List<dynamic>;
    return data
        .map((json) => AchievementModel.fromJson(json as Map<String, dynamic>))
        .toList();
  }
}

