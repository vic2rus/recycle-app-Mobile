import 'package:flutter/foundation.dart';
import '../../domain/repositories/dashboard_repository.dart';
import '../datasources/dashboard_remote_datasource.dart';
import '../datasources/dashboard_local_datasource.dart';
import '../models/dashboard_model.dart';

/// Concrete implementation of DashboardRepository that coordinates remote and local data sources with caching strategy.
class DashboardRepositoryImpl implements DashboardRepository {
  final DashboardRemoteDataSource _remoteDataSource;
  final DashboardLocalDataSource _localDataSource;

  const DashboardRepositoryImpl(
    this._remoteDataSource,
    this._localDataSource,
  );

  @override
  Future<DashboardModel> getDashboardData() async {
    try {
      // Return cached data immediately and refresh in background if available
      final cachedData = await _localDataSource.getCachedDashboardData();

      if (cachedData != null) {
        _refreshDataInBackground();
        return cachedData;
      }

      // No valid cache — fetch from remote
      final remoteData = await _remoteDataSource.getDashboardData();
      await _localDataSource.saveDashboardData(remoteData);
      return remoteData;
    } catch (e) {
      // Fall back to any cached data (even expired) before propagating the error
      final fallbackData = await _localDataSource.getCachedDashboardData();
      if (fallbackData != null) return fallbackData;
      rethrow;
    }
  }

  /// Get cached dashboard data directly without fetching from remote.
  @override
  Future<DashboardModel?> getCachedDashboardData() async {
    try {
      return await _localDataSource.getCachedDashboardData();
    } catch (e) {
      if (kDebugMode) print('DashboardRepository: Error getting cached data: $e');
      return null;
    }
  }

  /// Refresh data in background without blocking the UI.
  void _refreshDataInBackground() {
    Future.microtask(() async {
      try {
        final freshData = await _remoteDataSource.getDashboardData();
        await _localDataSource.saveDashboardData(freshData);
      } catch (e) {
        // Silently fail — user already has cached data
      }
    });
  }
}
