import 'package:dio/dio.dart';

import 'app_failure.dart';

class ApiException implements Exception {
  ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;

  factory ApiException.fromDio(DioException error) {
    final failure = mapDioToFailure(error);
    return ApiException(
      failure.message,
      statusCode: error.response?.statusCode,
    );
  }

  static String describe(Object error) {
    if (error is ApiException) return error.message;
    if (error is DioException) return mapDioToFailure(error).message;
    return describeFailure(error);
  }
}

AppFailure mapDioToFailure(DioException error) {
  final statusCode = error.response?.statusCode;
  final data = error.response?.data;

  if (error.type == DioExceptionType.connectionError ||
      error.type == DioExceptionType.connectionTimeout) {
    return const NetworkFailure();
  }
  if (error.type == DioExceptionType.receiveTimeout ||
      error.type == DioExceptionType.sendTimeout) {
    return const TimeoutFailure();
  }

  String? serverMessage;
  if (data is Map<String, dynamic>) {
    final raw = data['message'];
    if (raw is String) {
      serverMessage = raw;
    } else if (raw is List) {
      serverMessage = raw.join(', ');
    } else if (data['error'] is String) {
      serverMessage = data['error'] as String;
    }
  } else if (error.message != null && error.response == null) {
    serverMessage = error.message;
  }

  if (statusCode == 401) {
    return UnauthorizedFailure(
      serverMessage ?? 'Tu sesión expiró o no tienes autorización.',
    );
  }
  if (serverMessage != null) {
    return ServerFailure(serverMessage, statusCode: statusCode);
  }
  return const UnexpectedFailure();
}
