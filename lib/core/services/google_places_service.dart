import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:recycler_app_mobile/core/config/api_keys.dart';

/// Model for a Google Places prediction
class PlacePrediction {
  final String description;
  final String placeId;
  final String? lat;
  final String? lng;

  PlacePrediction({
    required this.description,
    required this.placeId,
    this.lat,
    this.lng,
  });

  factory PlacePrediction.fromJson(Map<String, dynamic> json) {
    return PlacePrediction(
      description: json['description'] ?? '',
      placeId: json['place_id'] ?? '',
    );
  }

  PlacePrediction copyWith({
    String? description,
    String? placeId,
    String? lat,
    String? lng,
  }) {
    return PlacePrediction(
      description: description ?? this.description,
      placeId: placeId ?? this.placeId,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
    );
  }
}

/// Service to handle Google Places API calls directly
class GooglePlacesService {
  final Dio _dio = Dio(BaseOptions(
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 15),
    sendTimeout: const Duration(seconds: 30),
  ));
  final String _baseUrl = 'https://maps.googleapis.com/maps/api/place';

  /// Get place predictions based on input text
  Future<List<PlacePrediction>> getPredictions(String input) async {
    if (input.isEmpty) return [];

    try {
      // Using the standard Autocomplete API (compatible with "Places API")
      // Note: If using "Places API (New)", the endpoint and payload would be different.
      // We stick to the standard one as it's what the previous package used and user confirmed it worked.
      final response = await _dio.get(
        '$_baseUrl/autocomplete/json',
        queryParameters: {
          'input': input,
          'key': ApiKeys.googlePlacesApiKey,
          'components': 'country:ng', // Restricted to Nigeria as per previous config
        },
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['status'] == 'OK' || data['status'] == 'ZERO_RESULTS') {
          final predictions = data['predictions'] as List?;
          if (predictions != null) {
            return predictions
                .map((e) => PlacePrediction.fromJson(e))
                .toList();
          }
        } else {
          debugPrint('Google Places Error: ${data['status']} - ${data['error_message']}');
        }
      }
    } catch (e) {
      debugPrint('Error fetching predictions: $e');
    }
    return [];
  }

  /// Get place details (lat/lng) for a specific place ID
  Future<PlacePrediction?> getPlaceDetails(PlacePrediction prediction) async {
    try {
      final response = await _dio.get(
        '$_baseUrl/details/json',
        queryParameters: {
          'place_id': prediction.placeId,
          'fields': 'geometry', // We only need geometry (lat/lng)
          'key': ApiKeys.googlePlacesApiKey,
        },
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['status'] == 'OK') {
          final result = data['result'];
          if (result != null && result['geometry'] != null) {
            final location = result['geometry']['location'];
            return prediction.copyWith(
              lat: location['lat'].toString(),
              lng: location['lng'].toString(),
            );
          }
        } else {
          debugPrint('Google Places Details Error: ${data['status']} - ${data['error_message']}');
        }
      }
    } catch (e) {
      debugPrint('Error fetching place details: $e');
    }
    return null;
  }
}

