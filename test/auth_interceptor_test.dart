import 'dart:convert';
import 'dart:typed_data';

import 'package:auth_katalog_app/data/network/auth_interceptor.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/in_memory_token_store.dart';

void main() {
  const oldAccess = 'old-access';
  const oldRefresh = 'old-refresh';
  const newAccess = 'new-access';
  const newRefresh = 'new-refresh';

  Dio buildDio({
    required InMemoryTokenStore store,
    required HttpClientAdapter adapter,
    void Function()? onRefreshFailed,
  }) {
    final dio = Dio(
      BaseOptions(
        baseUrl: 'https://dummyjson.com',
        headers: const {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );
    dio.httpClientAdapter = adapter;
    dio.interceptors.add(
      AuthInterceptor(
        tokenStore: store,
        dio: dio,
        onRefreshFailed: onRefreshFailed ?? () {},
      ),
    );
    return dio;
  }

  test(
    'single-flight: 3 concurrent 401s trigger /auth/refresh exactly once',
    () async {
      final store = InMemoryTokenStore(
        accessToken: oldAccess,
        refreshToken: oldRefresh,
      );
      final adapter = _RecordingAdapter(
        newAccessToken: newAccess,
        newRefreshToken: newRefresh,
      );
      final dio = buildDio(store: store, adapter: adapter);

      final responses = await Future.wait([
        dio.get<Map<String, dynamic>>('/auth/me'),
        dio.get<Map<String, dynamic>>('/auth/me'),
        dio.get<Map<String, dynamic>>('/auth/me'),
      ]);

      expect(adapter.refreshCalls, 1);
      expect(responses, hasLength(3));
      expect(responses.every((r) => r.statusCode == 200), isTrue);
      expect(responses.every((r) => r.data?['username'] == 'emilys'), isTrue);
      expect(await store.readAccessToken(), newAccess);
      expect(await store.readRefreshToken(), newRefresh);
    },
  );

  test('refresh failure clears tokens and notifies session expired', () async {
    final store = InMemoryTokenStore(
      accessToken: oldAccess,
      refreshToken: oldRefresh,
    );
    var expired = false;
    final adapter = _RecordingAdapter(refreshFails: true);
    final dio = buildDio(
      store: store,
      adapter: adapter,
      onRefreshFailed: () => expired = true,
    );

    await expectLater(
      dio.get<Map<String, dynamic>>('/auth/me'),
      throwsA(isA<DioException>()),
    );
    expect(adapter.refreshCalls, 1);
    expect(expired, isTrue);
    expect(await store.hasTokens(), isFalse);
  });
}

class _RecordingAdapter implements HttpClientAdapter {
  _RecordingAdapter({
    this.newAccessToken = 'new-access',
    this.newRefreshToken = 'new-refresh',
    this.refreshFails = false,
  });

  final String newAccessToken;
  final String newRefreshToken;
  final bool refreshFails;

  int refreshCalls = 0;

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final path = options.uri.path;

    if (path.endsWith('/auth/refresh')) {
      refreshCalls++;
      await Future<void>.delayed(const Duration(milliseconds: 40));
      if (refreshFails) {
        return _jsonBody({'message': 'Invalid refresh token'}, 401);
      }
      return _jsonBody({
        'accessToken': newAccessToken,
        'refreshToken': newRefreshToken,
      }, 200);
    }

    if (path.endsWith('/auth/me')) {
      final authorization = options.headers['Authorization'];
      if (authorization == 'Bearer $newAccessToken') {
        return _jsonBody({'id': 1, 'username': 'emilys'}, 200);
      }
      return _jsonBody({'message': 'Token expired'}, 401);
    }

    return _jsonBody({'message': 'Not found'}, 404);
  }

  ResponseBody _jsonBody(Map<String, dynamic> json, int status) {
    return ResponseBody.fromString(
      jsonEncode(json),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }
}
