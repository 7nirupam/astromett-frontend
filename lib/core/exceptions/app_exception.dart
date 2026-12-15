import 'package:dio/dio.dart';

/// Base typed exception for consistent error handling across services & UI.
sealed class AppException implements Exception {
  const AppException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

class NetworkException extends AppException {
  const NetworkException(super.message, {super.statusCode});
}

class AuthException extends AppException {
  const AuthException(super.message, {super.statusCode});
}

class PermissionException extends AppException {
  const PermissionException(super.message, {super.statusCode});
}

class ValidationException extends AppException {
  const ValidationException(super.message, {super.statusCode});
}

class NotFoundException extends AppException {
  const NotFoundException(super.message, {super.statusCode});
}

class UnknownException extends AppException {
  const UnknownException(super.message, {super.statusCode});
}

/// Maps [DioException] into domain-level [AppException] instances.
AppException mapDioException(DioException error) {
  final status = error.response?.statusCode;
  if (error.type == DioExceptionType.connectionTimeout ||
      error.type == DioExceptionType.receiveTimeout ||
      error.type == DioExceptionType.connectionError) {
    return const NetworkException(
      'Unable to connect to Astromett servers. Please check your connection.',
    );
  }

  return switch (status) {
    401 => AuthException(
      'Session expired. Please sign in again.',
      statusCode: status,
    ),
    403 => PermissionException(
      'You do not have permission for this action.',
      statusCode: status,
    ),
    404 => NotFoundException(
      'Requested resource was not found.',
      statusCode: status,
    ),
    422 => ValidationException(
      'Please review the submitted details.',
      statusCode: status,
    ),
    _ => UnknownException(
      error.message ?? 'An unexpected error occurred.',
      statusCode: status,
    ),
  };
}
