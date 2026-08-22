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
      throw const ServerException('Permintaan dibatalkan.');
    case DioExceptionType.badCertificate:
      throw const ServerException();
    case DioExceptionType.unknown:
    case DioExceptionType.transformTimeout:
      if (_looksOffline(error)) {
        throw const NetworkException();
      }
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
  if (status != null && status >= 500) {
    return const ServerException();
  }
  return ServerException(message ?? 'Server sedang bermasalah.');
}

bool _looksOffline(DioException error) {
  if (error.response != null) return false;
  final blob = '${error.message} ${error.error}'.toLowerCase();
  return blob.contains('socketexception') ||
      blob.contains('failed host lookup') ||
      blob.contains('network is unreachable') ||
      blob.contains('connection failed') ||
      blob.contains('connection reset') ||
      blob.contains('software caused connection abort') ||
      blob.contains('nodename nor servname') ||
      blob.contains('os error');
}

String? _messageOf(dynamic data) {
  if (data is Map && data['message'] != null) {
    return data['message'].toString();
  }
  return null;
}
