import 'package:dio/dio.dart';
import 'package:recycler_app_mobile/core/network/api_endpoints.dart';
import 'package:recycler_app_mobile/core/network/network_exceptions.dart';
import 'dart:developer' as developer;

/// ApiClient
///
/// Intent:
/// - Provides a centralized HTTP client for making API requests with proper error handling.
/// - Configures base URL, timeouts, and interceptors for consistent API communication.
///
/// Inputs:
/// - None for initialization, various parameters for HTTP methods.
///
/// Outputs:
/// - HTTP responses wrapped in proper error handling.
///
/// Side effects:
/// - Makes network requests to external APIs.
/// - Logs request/response information in debug mode.
class ApiClient {
  late final Dio _dio;
  
  ApiClient() {
    _dio = Dio(BaseOptions(
      baseUrl: ApiEndpoints.baseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      sendTimeout: const Duration(seconds: 30),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ));
    
    _setupInterceptors();
  }

  /// _setupInterceptors
  ///
  /// Intent:
  /// - Configure request/response interceptors for logging and error handling.
  ///
  /// Inputs: None.
  /// Outputs: None.
  /// Side effects: Modifies the Dio instance with interceptors.
  void _setupInterceptors() {
    _dio.interceptors.add(
      LogInterceptor(
        requestBody: true,
        responseBody: true,
        logPrint: (object) {
          // Only log in debug mode
          assert(() {
            developer.log(object.toString(), name: 'ApiClient');
            return true;
          }());
        },
      ),
    );
  }

  /// post
  ///
  /// Intent:
  /// - Make a POST request to the specified endpoint with proper error handling.
  ///
  /// Inputs:
  /// - endpoint: The API endpoint path.
  /// - data: The request body data.
  /// - headers: Optional additional headers.
  ///
  /// Outputs:
  /// - Returns the response data on success.
  /// - Throws NetworkException on failure.
  ///
  /// Side effects:
  /// - Makes HTTP POST request to external API.
  Future<Map<String, dynamic>> post(
    String endpoint, {
    Map<String, dynamic>? data,
    Map<String, String>? headers,
  }) async {
    try {
      final response = await _dio.post(
        endpoint,
        data: data,
        options: Options(headers: headers),
      );
      return _handleResponse(response);
    } on DioException catch (e) {
      throw NetworkException.fromDioException(e);
    } catch (e) {
      throw NetworkException(
        message: 'Unexpected error occurred',
        type: NetworkExceptionType.unknown,
      );
    }
  }

  /// get
  ///
  /// Intent:
  /// - Make a GET request to the specified endpoint with proper error handling.
  ///
  /// Inputs:
  /// - endpoint: The API endpoint path.
  /// - queryParameters: Optional query parameters.
  /// - headers: Optional additional headers.
  ///
  /// Outputs:
  /// - Returns the response data on success.
  /// - Throws NetworkException on failure.
  ///
  /// Side effects:
  /// - Makes HTTP GET request to external API.
  Future<Map<String, dynamic>> get(
    String endpoint, {
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
  }) async {
    try {
      final response = await _dio.get(
        endpoint,
        queryParameters: queryParameters,
        options: Options(headers: headers),
      );
      return _handleResponse(response);
    } on DioException catch (e) {
      throw NetworkException.fromDioException(e);
    } catch (e) {
      throw NetworkException(
        message: 'Unexpected error occurred',
        type: NetworkExceptionType.unknown,
      );
    }
  }

  /// _handleResponse
  ///
  /// Intent:
  /// - Process the HTTP response and extract data or throw appropriate exceptions.
  ///
  /// Inputs:
  /// - response: The Dio Response object.
  ///
  /// Outputs:
  /// - Returns the response data as Map String dynamic.
  /// - Throws NetworkException for error responses.
  ///
  /// Side effects: None.
  Map<String, dynamic> _handleResponse(Response response) {
    if (response.statusCode != null && 
        response.statusCode! >= 200 && 
        response.statusCode! < 300) {
      
      if (response.data is Map<String, dynamic>) {
        return response.data as Map<String, dynamic>;
      } else {
        throw NetworkException(
          message: 'Invalid response format',
          type: NetworkExceptionType.parsing,
        );
      }
    } else {
      throw NetworkException(
        message: 'HTTP ${response.statusCode}: ${response.statusMessage}',
        type: NetworkExceptionType.server,
        statusCode: response.statusCode,
      );
    }
  }
}