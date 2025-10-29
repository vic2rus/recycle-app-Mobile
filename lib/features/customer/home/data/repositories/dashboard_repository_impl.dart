import 'package:flutter/foundation.dart';
import '../../../../../features/auth/presentation/providers/auth_provider.dart';
import '../../domain/repositories/dashboard_repository.dart';
import '../datasources/dashboard_remote_datasource.dart';
import '../datasources/dashboard_local_datasource.dart';
import '../models/dashboard_model.dart';

/// Concrete implementation of DashboardRepository that coordinates remote and local data sources with caching strategy.
class DashboardRepositoryImpl implements DashboardRepository {
  final DashboardRemoteDataSource _remoteDataSource;
  final DashboardLocalDataSource _localDataSource;
  final AuthProvider _authProvider;

  const DashboardRepositoryImpl(
    this._remoteDataSource,
    this._localDataSource,
    this._authProvider,
  );

  @override
  Future<DashboardModel> getDashboardData() async {
    // Get access token from auth provider
    final accessToken = _authProvider.currentUser?.accessToken;
    
    if (accessToken == null) {
      throw Exception('User not authenticated');
    }

    try {
      // First, try to get cached data if it exists and is not expired
      final cachedData = await _localDataSource.getCachedDashboardData();
      
      if (cachedData != null) {
        if (kDebugMode) {
          print('DashboardRepository: Returning cached data');
        }
        
        // Return cached data immediately and refresh in background
        _refreshDataInBackground(accessToken);
        return cachedData;
      }
      
      // No valid cache, fetch from remote
      if (kDebugMode) {
        print('DashboardRepository: No valid cache, fetching from remote');
      }
      
      final remoteData = await _remoteDataSource.getDashboardData(accessToken: accessToken);
      
      // Cache the fresh data
      await _localDataSource.saveDashboardData(remoteData);
      
      return remoteData;
    } catch (e) {
      // If remote fetch fails, try to return any cached data (even if expired) as fallback
      final fallbackData = await _localDataSource.getCachedDashboardData();
      if (fallbackData != null) {
        if (kDebugMode) {
          print('DashboardRepository: Remote fetch failed, returning stale cached data as fallback');
        }
        return fallbackData;
      }
      
      // No fallback available, rethrow the error
      rethrow;
    }
  }

  /// Get cached dashboard data directly without fetching from remote
  @override
  Future<DashboardModel?> getCachedDashboardData() async {
    try {
      return await _localDataSource.getCachedDashboardData();
    } catch (e) {
      if (kDebugMode) {
        print('DashboardRepository: Error getting cached data: $e');
      }
      return null;
    }
  }

  /// Refresh data in background without blocking the UI
  void _refreshDataInBackground(String accessToken) {
    Future.microtask(() async {
      try {
        if (kDebugMode) {
          print('DashboardRepository: Refreshing data in background');
        }
        
        final freshData = await _remoteDataSource.getDashboardData(accessToken: accessToken);
        await _localDataSource.saveDashboardData(freshData);
        
        if (kDebugMode) {
          print('DashboardRepository: Background refresh completed');
        }
      } catch (e) {
        if (kDebugMode) {
          print('DashboardRepository: Background refresh failed: $e');
        }
        // Silently fail background refresh - user already has cached data
      }
    });
  }
}