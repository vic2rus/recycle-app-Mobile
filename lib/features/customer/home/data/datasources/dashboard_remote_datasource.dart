import '../../../../../core/network/api_endpoints.dart';
import '../../../../../core/network/api_client.dart';
import '../models/dashboard_model.dart';

/// Handle all dashboard-related API calls and abstract API communication details from repository layer.
abstract class DashboardRemoteDataSource {
  /// Fetch dashboard data for authenticated customer user.
  Future<DashboardModel> getDashboardData({required String accessToken});
}

/// Concrete implementation of DashboardRemoteDataSource using ApiClient for HTTP operations.
class DashboardRemoteDataSourceImpl implements DashboardRemoteDataSource {
  final ApiClient _apiClient;

  const DashboardRemoteDataSourceImpl(this._apiClient);

  @override
  Future<DashboardModel> getDashboardData({required String accessToken}) async {
    final response = await _apiClient.get(
      ApiEndpoints.customerDashboard,
      headers: {
        'Authorization': 'Bearer $accessToken',
      },
    );

    return DashboardModel.fromJson(response);
  }
}