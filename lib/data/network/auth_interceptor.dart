import 'package:dio/dio.dart';

import '../../core/constants/api_constants.dart';
import '../../core/error/app_exception.dart';
import '../auth/auth_models.dart';
import '../auth/token_store.dart';

const _retriedExtraKey = 'auth_retried';

class AuthInterceptor extends Interceptor {
  AuthInterceptor({
    required this.tokenStore,
    required this.dio,
    required this.onRefreshFailed,
  });

  final TokenStore tokenStore;
  final Dio dio;
  final void Function() onRefreshFailed;

  Future<void>? _refreshInFlight;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (!_isAnonymousAuthCall(options)) {
      final access = await tokenStore.readAccessToken();
      if (access != null && access.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $access';
      }
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (!_shouldAttemptRefresh(err)) {
      handler.next(err);
      return;
    }

    try {
      await _refreshSingleFlight();
      final access = await tokenStore.readAccessToken();
      final request = err.requestOptions;
      if (access != null && access.isNotEmpty) {
        request.headers['Authorization'] = 'Bearer $access';
      }
      request.extra[_retriedExtraKey] = true;
      final response = await dio.fetch<dynamic>(request);
      handler.resolve(response);
    } catch (_) {
      await tokenStore.clear();
      onRefreshFailed();
      handler.next(err);
    }
  }

  bool _shouldAttemptRefresh(DioException err) {
    if (err.response?.statusCode != 401) return false;
    if (_isAnonymousAuthCall(err.requestOptions)) return false;
    if (err.requestOptions.extra[_retriedExtraKey] == true) return false;
    return true;
  }

  bool _isAnonymousAuthCall(RequestOptions options) {
    final path = '${options.path} ${options.uri.path}';
    return path.contains(ApiConstants.login) ||
        path.contains(ApiConstants.refresh);
  }

  Future<void> _refreshSingleFlight() {
    return _refreshInFlight ??= _refresh().whenComplete(() {
      _refreshInFlight = null;
    });
  }

  Future<void> _refresh() async {
    final refreshToken = await tokenStore.readRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) {
      throw const UnauthorizedException();
    }

    final response = await dio.post<Map<String, dynamic>>(
      ApiConstants.refresh,
      data: {
        'refreshToken': refreshToken,
        'expiresInMins': ApiConstants.accessTokenExpiresInMins,
      },
    );
    final body = response.data;
    if (body == null) {
      throw const ServerException('Refresh gagal: response kosong.');
    }
    await tokenStore.save(AuthTokens.fromJson(body));
  }
}
