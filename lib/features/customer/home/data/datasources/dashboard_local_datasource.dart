import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/dashboard_model.dart';

/// Handle local storage of dashboard data using SharedPreferences.
abstract class DashboardLocalDataSource {
  /// Save dashboard data to local storage with timestamp.
  Future<void> saveDashboardData(DashboardModel dashboardData);

  /// Retrieve cached dashboard data from local storage.
  Future<DashboardModel?> getCachedDashboardData();

  /// Check if cached dashboard data exists and is still valid.
  Future<bool> hasCachedData();

  /// Check if cached data is expired based on cache duration.
  Future<bool> isCacheExpired();

  /// Remove all cached dashboard data from local storage.
  Future<void> clearCache();
}

/// Concrete implementation of DashboardLocalDataSource using SharedPreferences.
/// Handles JSON serialization/deserialization and cache expiration logic.
class DashboardLocalDataSourceImpl implements DashboardLocalDataSource {
  final SharedPreferences _prefs;
  static const String _dashboardDataKey = 'dashboard_data';
  static const String _cacheTimestampKey = 'dashboard_cache_timestamp';
  
  /// Cache duration in minutes - data is considered fresh for 5 minutes
  static const int _cacheDurationMinutes = 5;

  const DashboardLocalDataSourceImpl(this._prefs);

  @override
  Future<void> saveDashboardData(DashboardModel dashboardData) async {
    try {
      // Convert dashboard data to JSON
      final dashboardJson = jsonEncode(dashboardData.toJson());
      
      // Save dashboard JSON and current timestamp
      await _prefs.setString(_dashboardDataKey, dashboardJson);
      await _prefs.setInt(_cacheTimestampKey, DateTime.now().millisecondsSinceEpoch);
      
      if (kDebugMode) {
        print('DashboardLocalDataSource: Dashboard data cached successfully');
      }
    } catch (e) {
      if (kDebugMode) {
        print('DashboardLocalDataSource: Error saving dashboard data: $e');
      }
      // Clear corrupted data on save error
      await clearCache();
    }
  }

  @override
  Future<DashboardModel?> getCachedDashboardData() async {
    try {
      if (kDebugMode) {
        print('DashboardLocalDataSource: Getting cached dashboard data...');
      }
      
      // Check if cache exists and is not expired
      if (!await hasCachedData() || await isCacheExpired()) {
        if (kDebugMode) {
          print('DashboardLocalDataSource: No valid cached data found');
        }
        return null;
      }
      
      // Get cached dashboard JSON
      final dashboardJson = _prefs.getString(_dashboardDataKey);
      
      if (dashboardJson != null) {
        // Parse dashboard data from JSON
        final dashboardMap = jsonDecode(dashboardJson) as Map<String, dynamic>;
        final dashboardData = DashboardModel.fromJson(dashboardMap);
        
        if (kDebugMode) {
          print('DashboardLocalDataSource: Successfully retrieved cached dashboard data');
        }
        return dashboardData;
      }
      
      return null;
    } catch (e) {
      if (kDebugMode) {
        print('DashboardLocalDataSource: Error parsing cached dashboard data: $e');
      }
      // Clear corrupted data
      await clearCache();
      return null;
    }
  }

  @override
  Future<bool> hasCachedData() async {
    return _prefs.containsKey(_dashboardDataKey) && 
           _prefs.containsKey(_cacheTimestampKey);
  }

  @override
  Future<bool> isCacheExpired() async {
    if (!await hasCachedData()) {
      return true;
    }
    
    final cacheTimestamp = _prefs.getInt(_cacheTimestampKey);
    if (cacheTimestamp == null) {
      return true;
    }
    
    final cacheTime = DateTime.fromMillisecondsSinceEpoch(cacheTimestamp);
    final now = DateTime.now();
    final difference = now.difference(cacheTime);
    
    final isExpired = difference.inMinutes >= _cacheDurationMinutes;
    
    if (kDebugMode) {
      print('DashboardLocalDataSource: Cache age: ${difference.inMinutes} minutes, expired: $isExpired');
    }
    
    return isExpired;
  }

  @override
  Future<void> clearCache() async {
    await _prefs.remove(_dashboardDataKey);
    await _prefs.remove(_cacheTimestampKey);
    
    if (kDebugMode) {
      print('DashboardLocalDataSource: Cache cleared');
    }
  }
}