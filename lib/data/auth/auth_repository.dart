import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/api_constants.dart';
import '../../core/error/app_exception.dart';
import '../network/dio_error_mapper.dart';
import '../network/dio_provider.dart';
import 'auth_models.dart';
import 'token_store.dart';

abstract class AuthRepository {
  Future<UserProfile> login({
    required String username,
    required String password,
  });

  Future<AuthTokens> refreshTokens();

  Future<UserProfile> fetchMe();

  Future<bool> hasSession();

  Future<void> clearSession();
}

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required this.dio,
    required this.tokenStore,
  });

  final Dio dio;
  final TokenStore tokenStore;

  @override
  Future<UserProfile> login({
    required String username,
    required String password,
  }) async {
    try {
      final response = await dio.post<Map<String, dynamic>>(
        ApiConstants.login,
        data: {
          'username': username,
          'password': password,
          'expiresInMins': ApiConstants.accessTokenExpiresInMins,
        },
      );
      final body = response.data;
      if (body == null) {
        throw const ServerException('Login gagal: response kosong.');
      }
      final login = LoginResponse.fromJson(body);
      await tokenStore.save(login.tokens);
      return login.profile;
    } on DioException catch (error) {
      throwMappedDioError(error);
    }
  }

  @override
  Future<AuthTokens> refreshTokens() async {
    final refreshToken = await tokenStore.readRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) {
      throw const UnauthorizedException();
    }

    try {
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
      final tokens = AuthTokens.fromJson(body);
      await tokenStore.save(tokens);
      return tokens;
    } on DioException catch (error) {
      throwMappedDioError(error);
    }
  }

  @override
  Future<UserProfile> fetchMe() async {
    try {
      final response = await dio.get<Map<String, dynamic>>(
        ApiConstants.me,
        options: Options(headers: await _bearerHeaders()),
      );
      final body = response.data;
      if (body == null) {
        throw const ServerException('Profil gagal dimuat.');
      }
      return UserProfile.fromJson(body);
    } on DioException catch (error) {
      throwMappedDioError(error);
    }
  }

  @override
  Future<bool> hasSession() => tokenStore.hasTokens();

  @override
  Future<void> clearSession() => tokenStore.clear();

  Future<Map<String, String>> _bearerHeaders() async {
    final access = await tokenStore.readAccessToken();
    if (access == null || access.isEmpty) {
      throw const UnauthorizedException();
    }
    return {'Authorization': 'Bearer $access'};
  }
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(
    dio: ref.watch(dioProvider),
    tokenStore: ref.watch(tokenStoreProvider),
  );
});
