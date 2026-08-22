import 'package:dio/dio.dart';

import '../../core/error/app_exception.dart';

Never throwMappedDioError(DioException error) {
  switch (error.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
    case DioExceptionType.connectionError:
      throw const NetworkException();
    case DioExceptionType.badResponse:
      throw _fromStatus(error);
    case DioExceptionType.cancel:
    case DioExceptionType.badCertificate:
    case DioExceptionType.unknown:
    case DioExceptionType.transformTimeout:
      throw const ServerException();
  }
}

AppException _fromStatus(DioException error) {
  final status = error.response?.statusCode;
  final message = _messageOf(error.response?.data);

  if (status == 401) {
    return UnauthorizedException(
      message ?? 'Sesi berakhir. Silakan masuk lagi.',
    );
  }
  if (status == 400) {
    return AuthException(message ?? 'Username atau password salah.');
  }
  return ServerException(message ?? 'Server sedang bermasalah.');
}

String? _messageOf(dynamic data) {
  if (data is Map && data['message'] != null) {
    return data['message'].toString();
  }
  return null;
}
