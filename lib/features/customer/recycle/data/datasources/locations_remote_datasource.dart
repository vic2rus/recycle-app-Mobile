import 'package:recycler_app_mobile/core/network/api_client.dart';
import 'package:recycler_app_mobile/core/network/api_endpoints.dart';
import '../models/dropoff_location.dart';

abstract class LocationsRemoteDataSource {
  Future<List<DropoffLocation>> getLocations();
}

class LocationsRemoteDataSourceImpl implements LocationsRemoteDataSource {
  final ApiClient _apiClient;

  const LocationsRemoteDataSourceImpl(this._apiClient);

  @override
  Future<List<DropoffLocation>> getLocations() async {
    final response = await _apiClient.get(ApiEndpoints.locations);

    final dynamic dataNode = response['data'];

    // The endpoint may return nested states -> lgas -> locations; flatten them.
    final List<DropoffLocation> flattened = [];

    if (dataNode is List) {
      // If already a flat list of locations
      for (final item in dataNode) {
        if (item is Map<String, dynamic>) {
          flattened.add(DropoffLocation.fromJson(item));
        }
      }
    } else if (dataNode is Map<String, dynamic>) {
      // Attempt to read nested structures
      final List<dynamic> states = dataNode['items'] as List<dynamic>? ?? dataNode['states'] as List<dynamic>? ?? [];
      for (final state in states) {
        if (state is Map<String, dynamic>) {
          final String? stateName = state['name'] as String?;
          final List<dynamic> lgas = state['lgas'] as List<dynamic>? ?? [];
          for (final lga in lgas) {
            if (lga is Map<String, dynamic>) {
              final String? lgaName = lga['name'] as String?;
              final List<dynamic> locations = lga['locations'] as List<dynamic>? ?? [];
              for (final loc in locations) {
                if (loc is Map<String, dynamic>) {
                  flattened.add(DropoffLocation.fromJsonWithContext(loc, stateName: stateName, lgaName: lgaName));
                }
              }
            }
          }

          // Some APIs place locations directly under state
          final List<dynamic> stateLocations = state['locations'] as List<dynamic>? ?? [];
          for (final loc in stateLocations) {
            if (loc is Map<String, dynamic>) {
              flattened.add(DropoffLocation.fromJsonWithContext(loc, stateName: stateName));
            }
          }
        }
      }

      // Fallback: direct list under 'locations'
      final List<dynamic> directLocations = dataNode['locations'] as List<dynamic>? ?? [];
      for (final loc in directLocations) {
        if (loc is Map<String, dynamic>) {
          flattened.add(DropoffLocation.fromJson(loc));
        }
      }
    }

    // Deduplicate by id
    final Map<int, DropoffLocation> byId = {
      for (final l in flattened) l.id: l,
    };

    return byId.values.toList();
  }
}