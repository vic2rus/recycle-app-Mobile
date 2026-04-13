import '../../data/models/dashboard_model.dart';

/// Repository interface for dashboard data operations, abstracting data layer from business logic.
abstract class DashboardRepository {
  /// Fetch dashboard data for authenticated customer user.
  Future<DashboardModel> getDashboardData();

  /// Get cached dashboard data directly without fetching from remote.
  Future<DashboardModel?> getCachedDashboardData();
}