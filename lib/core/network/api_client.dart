import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import 'package:recycler_app_mobile/core/network/api_endpoints.dart';
import 'package:recycler_app_mobile/core/network/network_exceptions.dart';
import 'dart:developer' as developer;

/// Provides a centralized HTTP client for making API requests with proper error handling.
/// Side effects: Makes network requests to external APIs. Logs request/response information in debug mode.
class ApiClient {
  late final Dio _dio;
  Function()? _onUnauthorized;
  String Function()? _authTokenProvider;
  bool _isHandlingUnauthorized = false;
  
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
    
    if (kDebugMode) {
      debugPrint('Initializing ApiClient with base URL: ${ApiEndpoints.baseUrl}');
    }
    _setupInterceptors();
  }

  /// Set callback function to handle unauthorized responses (401 errors)
  void setUnauthorizedCallback(Function() callback) {
    _onUnauthorized = callback;
  }

  /// Set a provider function to supply the current auth token for all requests
  void setAuthTokenProvider(String Function() provider) {
    _authTokenProvider = provider;
  }

  /// Configure request/response interceptors for logging and error handling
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

    // Attach Authorization header automatically if available and not explicitly provided
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          try {
            final token = _authTokenProvider?.call();
            final hasExplicitAuthHeader = options.headers.containsKey('Authorization');
            if (token != null && token.isNotEmpty && !hasExplicitAuthHeader) {
              options.headers['Authorization'] = 'Bearer $token';
            }
          } catch (_) {
            // Ignore token provider errors and proceed without auth header
          }
          handler.next(options);
        },
      ),
    );

    // Add response interceptor to handle unauthorized responses
    _dio.interceptors.add(
      InterceptorsWrapper(
        onError: (DioException error, ErrorInterceptorHandler handler) {
          // Check if this is a 401 unauthorized error and not from login endpoints
          if (error.response?.statusCode == 401 && _onUnauthorized != null && !_isHandlingUnauthorized) {
            final path = error.requestOptions.path;
            final isLoginRoute = path == ApiEndpoints.customerLogin ||
                path == ApiEndpoints.agentLogin ||
                path == ApiEndpoints.adminLogin ||
                path == ApiEndpoints.changePassword;
            if (!isLoginRoute) {
              // Trigger logout/refresh callback for non-auth endpoints (only once)
              _isHandlingUnauthorized = true;
              _onUnauthorized!();
              // Reset flag after a delay to allow new sessions
              Future.delayed(const Duration(seconds: 2), () {
                _isHandlingUnauthorized = false;
              });
            }
          }
          // Continue with normal error handling
          handler.next(error);
        },
      ),
    );
  }

  /// Make a POST request to the specified endpoint with proper error handling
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
        message: 'Network request failed: $e',
        type: NetworkExceptionType.unknown,
        statusCode: 0,
      );
    }
  }

  /// Make a GET request to the specified endpoint with proper error handling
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

  /// Make a PUT request to the specified endpoint with proper error handling
  Future<Map<String, dynamic>> put(
    String endpoint, {
    Map<String, dynamic>? data,
    Map<String, String>? headers,
  }) async {
    try {
      final response = await _dio.put(
        endpoint,
        data: data,
        options: Options(headers: headers),
      );
      return _handleResponse(response);
    } on DioException catch (e) {
      throw NetworkException.fromDioException(e);
    } catch (e) {
      throw NetworkException(
        message: 'Network request failed: $e',
        type: NetworkExceptionType.unknown,
        statusCode: 0,
      );
    }
  }

  /// Make a PATCH request to the specified endpoint with proper error handling
  Future<Map<String, dynamic>> patch(
    String endpoint, {
    Map<String, dynamic>? data,
    Map<String, String>? headers,
  }) async {
    try {
      final response = await _dio.patch(
        endpoint,
        data: data,
        options: Options(headers: headers),
      );
      return _handleResponse(response);
    } on DioException catch (e) {
      throw NetworkException.fromDioException(e);
    } catch (e) {
      throw NetworkException(
        message: 'Network request failed: $e',
        type: NetworkExceptionType.unknown,
        statusCode: 0,
      );
    }
  }

  /// Make a DELETE request to the specified endpoint with proper error handling
  Future<Map<String, dynamic>> delete(
    String endpoint, {
    Map<String, dynamic>? data,
    Map<String, String>? headers,
  }) async {
    try {
      final response = await _dio.delete(
        endpoint,
        data: data,
        options: Options(headers: headers),
      );
      return _handleResponse(response);
    } on DioException catch (e) {
      throw NetworkException.fromDioException(e);
    } catch (e) {
      throw NetworkException(
        message: 'Network request failed: $e',
        type: NetworkExceptionType.unknown,
        statusCode: 0,
      );
    }
  }

  /// Process HTTP response and extract data or throw appropriate exceptions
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