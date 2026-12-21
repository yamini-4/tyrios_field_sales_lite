import 'package:core_common/core_common.dart';
import 'package:dio/dio.dart';

class DioErrorMapper {
  const DioErrorMapper._();

  static Failure map(DioException exception) {
    switch (exception.type) {
      case DioExceptionType.connectionError:
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const Failure.network();
      case DioExceptionType.cancel:
        return const Failure.network(message: 'Request was cancelled.');
      case DioExceptionType.badCertificate:
      case DioExceptionType.unknown:
        if (exception.response == null) {
          return const Failure.network();
        }
        return _mapResponse(exception.response!);
      case DioExceptionType.badResponse:
        final response = exception.response;
        if (response == null) {
          return const Failure.server();
        }
        return _mapResponse(response);
      default:
        return const Failure.server();
    }
  }

  static Failure _mapResponse(Response<dynamic> response) {
    final statusCode = response.statusCode ?? 500;
    final data = response.data;
    String? serverMessage;
    if (data is Map<String, dynamic>) {
      serverMessage =
          (data['error'] ?? data['message'])?.toString();
    }

    return switch (statusCode) {
      401 => Failure.unauthorized(
          message: serverMessage ?? 'Invalid credentials or session expired.',
        ),
      403 => Failure.permissionDenied(
          message: serverMessage ??
              'You do not have permission to perform this action.',
        ),
      409 => Failure.conflict(
          message: serverMessage ??
              'Lead changed on the server while you were offline.',
          serverData: data,
        ),
      400 || 422 => Failure.validation(
          message: serverMessage ?? 'Please check the submitted fields.',
        ),
      >= 500 => Failure.server(
          message: serverMessage ??
              'Server error (HTTP $statusCode). Please try again.',
          statusCode: statusCode,
        ),
      _ => Failure.server(
          message: serverMessage ?? 'Unexpected API error (HTTP $statusCode).',
          statusCode: statusCode,
        ),
    };
  }
}
