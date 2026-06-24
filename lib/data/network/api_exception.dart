import 'package:dio/dio.dart';

/// Hierarchy of typed exceptions thrown by the data layer.
///
/// Catch [ApiException] to handle all network-related errors uniformly,
/// or catch specific sub-types for fine-grained handling.
sealed class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => 'ApiException($statusCode): $message';
}

// ──────────────────────────────────────────────────────────────────────────────
// HTTP-status exceptions
// ──────────────────────────────────────────────────────────────────────────────

/// 400 Bad Request — malformed payload or validation error.
final class BadRequestException extends ApiException {
  const BadRequestException([String message = 'Bad request.'])
      : super(message, statusCode: 400);
}

/// 401 Unauthorized — missing or expired token.
final class UnauthorizedException extends ApiException {
  const UnauthorizedException([String message = 'Unauthorized. Please log in again.'])
      : super(message, statusCode: 401);
}

/// 403 Forbidden — valid token but insufficient permissions.
final class ForbiddenException extends ApiException {
  const ForbiddenException([String message = 'Access forbidden.'])
      : super(message, statusCode: 403);
}

/// 404 Not Found — requested resource does not exist.
final class NotFoundException extends ApiException {
  const NotFoundException([String message = 'Resource not found.'])
      : super(message, statusCode: 404);
}

/// 409 Conflict — e.g., duplicate registration.
final class ConflictException extends ApiException {
  const ConflictException([String message = 'Conflict with existing data.'])
      : super(message, statusCode: 409);
}

/// 422 Unprocessable Entity — server understood the request but could not process it.
final class UnprocessableException extends ApiException {
  const UnprocessableException([String message = 'Unprocessable entity.'])
      : super(message, statusCode: 422);
}

/// 429 Too Many Requests — rate limit exceeded.
final class TooManyRequestsException extends ApiException {
  const TooManyRequestsException([String message = 'Too many requests. Please slow down.'])
      : super(message, statusCode: 429);
}

/// 5xx Server Error — something went wrong on the backend.
final class ServerException extends ApiException {
  const ServerException([String message = 'Internal server error. Please try again later.', int statusCode = 500])
      : super(message, statusCode: statusCode);
}

// ──────────────────────────────────────────────────────────────────────────────
// Network / connectivity exceptions
// ──────────────────────────────────────────────────────────────────────────────

/// Request timed out (connect or receive timeout).
final class TimeoutException extends ApiException {
  const TimeoutException([String message = 'Request timed out. Check your connection.'])
      : super(message);
}

/// Device has no internet connectivity.
final class NoInternetException extends ApiException {
  const NoInternetException([String message = 'No internet connection.'])
      : super(message);
}

/// Response could not be parsed as expected JSON.
final class ParseException extends ApiException {
  const ParseException([String message = 'Failed to parse server response.'])
      : super(message);
}

/// Catch-all for any unclassified Dio / network error.
final class UnknownApiException extends ApiException {
  const UnknownApiException([String message = 'An unexpected error occurred.'])
      : super(message);
}

// ──────────────────────────────────────────────────────────────────────────────
// Mapping helper
// ──────────────────────────────────────────────────────────────────────────────

/// Converts a raw [DioException] into a typed [ApiException].
///
/// Call this inside the error-interceptor or service catch-blocks:
/// ```dart
/// } on DioException catch (e) {
///   throw ApiExceptionMapper.fromDioException(e);
/// }
/// ```
abstract final class ApiExceptionMapper {
  static ApiException fromDioException(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const TimeoutException();

      case DioExceptionType.connectionError:
        return const NoInternetException();

      case DioExceptionType.badResponse:
        return _fromStatusCode(e.response?.statusCode, e.response?.data);

      case DioExceptionType.cancel:
        return const UnknownApiException('Request was cancelled.');

      case DioExceptionType.badCertificate:
        return const UnknownApiException('Bad SSL certificate.');

      case DioExceptionType.unknown:
        // Handles SocketException, HandshakeException, etc.
        final msg = e.error?.toString() ?? e.message ?? 'Unknown error.';
        if (msg.toLowerCase().contains('socketexception') ||
            msg.toLowerCase().contains('network')) {
          return const NoInternetException();
        }
        return UnknownApiException(msg);
    }
  }

  static ApiException _fromStatusCode(int? statusCode, dynamic data) {
    // Try to extract a server-provided message from the response body.
    String serverMsg(String fallback) {
      try {
        if (data is Map<String, dynamic>) {
          return (data['message'] as String?) ??
              (data['error'] as String?) ??
              fallback;
        }
      } catch (_) {}
      return fallback;
    }

    return switch (statusCode) {
      400 => BadRequestException(serverMsg('Bad request.')),
      401 => UnauthorizedException(serverMsg('Unauthorized. Please log in again.')),
      403 => ForbiddenException(serverMsg('Access forbidden.')),
      404 => NotFoundException(serverMsg('Resource not found.')),
      409 => ConflictException(serverMsg('Conflict with existing data.')),
      422 => UnprocessableException(serverMsg('Unprocessable entity.')),
      429 => TooManyRequestsException(serverMsg('Too many requests.')),
      int s when s >= 500 => ServerException(serverMsg('Server error.'), s),
      _ => UnknownApiException(serverMsg('Unexpected status code: $statusCode')),
    };
  }
}
