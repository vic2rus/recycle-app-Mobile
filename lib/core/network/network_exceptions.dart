import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// Enumerate different types of network exceptions for better error categorization.
/// Inputs: None (enum definition). Outputs: Enum values for exception types. Side effects: None.
enum NetworkExceptionType {
  timeout,
  noInternet,
  server,
  unauthorized,
  forbidden,
  notFound,
  parsing,
  unknown,
}

/// Custom exception class for handling network-related errors with detailed information.
class NetworkException implements Exception {
  final String message;
  final NetworkExceptionType type;
  final int? statusCode;
  final String? errorCode;

  const NetworkException({
    required this.message,
    required this.type,
    this.statusCode,
    this.errorCode,
  });

  /// fromDioException
  ///
  /// Intent:
  /// - Factory constructor to create NetworkException from DioException.
  /// - Maps Dio-specific errors to our custom exception types.
  ///
  /// Inputs:
  /// - dioException: The original DioException from Dio HTTP client.
  ///
  /// Outputs:
  /// - NetworkException with appropriate type and message.
  ///
  /// Side effects: None.
  factory NetworkException.fromDioException(DioException dioException) {
    switch (dioException.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const NetworkException(
          message: 'Connection timeout. Please check your internet connection.',
          type: NetworkExceptionType.timeout,
        );
      
      case DioExceptionType.connectionError:
        return const NetworkException(
          message: 'No internet connection. Please check your network settings.',
          type: NetworkExceptionType.noInternet,
        );
      
      case DioExceptionType.badResponse:
        final statusCode = dioException.response?.statusCode;
        switch (statusCode) {
          case 401:
            return NetworkException(
              message: 'Invalid credentials. Please check your email and password.',
              type: NetworkExceptionType.unauthorized,
              statusCode: statusCode,
            );
          case 403:
            return NetworkException(
              message: 'Access forbidden. You don\'t have permission to access this resource.',
              type: NetworkExceptionType.forbidden,
              statusCode: statusCode,
            );
          case 404:
            return NetworkException(
              message: 'Resource not found.',
              type: NetworkExceptionType.notFound,
              statusCode: statusCode,
            );
          case 422:
            // Handle validation errors from the API
            final errorData = dioException.response?.data;
            
            // Log the full error response for debugging
            debugPrint('🔴 API Validation Error (422):');
            debugPrint('📍 URL: ${dioException.requestOptions.uri}');
            debugPrint('📤 Request Data: ${dioException.requestOptions.data}');
            debugPrint('📥 Response Data: $errorData');
            
            if (errorData is Map<String, dynamic>) {
              // Try to extract detailed validation errors
              if (errorData['errors'] != null) {
                final errors = errorData['errors'] as Map<String, dynamic>;
                final errorMessages = <String>[];
                
                errors.forEach((field, messages) {
                  if (messages is List) {
                    for (final message in messages) {
                      final messageStr = message.toString();
                      
                      // Check if the message already contains the field name to avoid duplication
                      final friendlyFieldName = _formatFieldName(field);
                      final fieldNameLower = friendlyFieldName.toLowerCase();
                      final messageLower = messageStr.toLowerCase();
                      
                      // If message already starts with "the [field]" or contains the field name, use it as-is
                      if (messageLower.startsWith('the $fieldNameLower') || 
                          messageLower.contains('$fieldNameLower field')) {
                        errorMessages.add(messageStr);
                      } else {
                        // Otherwise, prepend the friendly field name
                        errorMessages.add('$friendlyFieldName $messageStr');
                      }
                    }
                  }
                });
                
                if (errorMessages.isNotEmpty) {
                  final detailedMessage = errorMessages.join('\n');
                  debugPrint('📋 Validation Errors: $detailedMessage');
                  
                  return NetworkException(
                    message: detailedMessage,
                    type: NetworkExceptionType.server,
                    statusCode: statusCode,
                  );
                }
              }
              
              // Fallback to general message
              if (errorData['message'] != null) {
                final message = errorData['message'] as String;
                debugPrint('💬 API Message: $message');
                
                // Check for specific error codes that need special handling
                final errorCode = errorData['code'] as String?;
                
                return NetworkException(
                  message: message,
                  type: NetworkExceptionType.server,
                  statusCode: statusCode,
                  errorCode: errorCode,
                );
              }
            }
            
            return NetworkException(
              message: 'Validation error. Please check your input.',
              type: NetworkExceptionType.server,
              statusCode: statusCode,
            );
          case 500:
            // Extract error code and message from response data
            final errorData = dioException.response?.data;
            String message = 'Server error. Please try again later.';
            String? errorCode;
            
            if (errorData is Map<String, dynamic>) {
              if (errorData['message'] != null) {
                message = errorData['message'] as String;
              }
              errorCode = errorData['code'] as String?;
            }
            
            return NetworkException(
              message: message,
              type: NetworkExceptionType.server,
              statusCode: statusCode,
              errorCode: errorCode,
            );
          case 503:
            // Extract error code and message from response data for service unavailable
            final errorData = dioException.response?.data;
            String message = 'Service temporarily unavailable. Please try again later.';
            String? errorCode;
            
            if (errorData is Map<String, dynamic>) {
              if (errorData['message'] != null) {
                message = errorData['message'] as String;
              }
              errorCode = errorData['code'] as String?;
            }
            
            return NetworkException(
              message: message,
              type: NetworkExceptionType.server,
              statusCode: statusCode,
              errorCode: errorCode,
            );
          default:
            // Extract error code and message from response data for other status codes
            final errorData = dioException.response?.data;
            String message = 'Server error ($statusCode). Please try again later.';
            String? errorCode;
            
            if (errorData is Map<String, dynamic>) {
              if (errorData['message'] != null) {
                message = errorData['message'] as String;
              }
              errorCode = errorData['code'] as String?;
            }
            
            return NetworkException(
              message: message,
              type: NetworkExceptionType.server,
              statusCode: statusCode,
              errorCode: errorCode,
            );
        }
      
      case DioExceptionType.cancel:
        return const NetworkException(
          message: 'Request was cancelled.',
          type: NetworkExceptionType.unknown,
        );
      
      case DioExceptionType.unknown:
      default:
        return const NetworkException(
          message: 'An unexpected error occurred. Please try again.',
          type: NetworkExceptionType.unknown,
        );
    }
  }

  /// _formatFieldName
  ///
  /// Intent:
  /// - Convert API field names to user-friendly display names.
  /// - Remove underscores and capitalize appropriately.
  ///
  /// Inputs:
  /// - field: The API field name (e.g., "email", "first_name").
  ///
  /// Outputs:
  /// - String: User-friendly field name (e.g., "Email address", "First name").
  ///
  /// Side effects: None.
  static String _formatFieldName(String field) {
    switch (field.toLowerCase()) {
      case 'email':
        return 'Email address';
      case 'first_name':
        return 'First name';
      case 'last_name':
        return 'Last name';
      case 'phone':
        return 'Phone number';
      case 'password':
        return 'Password';
      case 'password_confirmation':
        return 'Password confirmation';
      case 'otp':
        return 'OTP code';
      default:
        // Capitalize first letter and replace underscores with spaces
        return field
            .replaceAll('_', ' ')
            .split(' ')
            .map((word) => word.isNotEmpty 
                ? '${word[0].toUpperCase()}${word.substring(1).toLowerCase()}'
                : word)
            .join(' ');
    }
  }

  @override
  String toString() {
    return 'NetworkException: $message (Type: $type, Status: $statusCode)';
  }
}