import 'package:auth_katalog_app/data/auth/auth_models.dart';
import 'package:auth_katalog_app/data/auth/token_store.dart';

class InMemoryTokenStore implements TokenStore {
  InMemoryTokenStore({this.accessToken, this.refreshToken});

  String? accessToken;
  String? refreshToken;

  @override
  Future<void> save(AuthTokens tokens) async {
    accessToken = tokens.accessToken;
    refreshToken = tokens.refreshToken;
  }

  @override
  Future<String?> readAccessToken() async => accessToken;

  @override
  Future<String?> readRefreshToken() async => refreshToken;

  @override
  Future<AuthTokens?> read() async {
    final access = accessToken;
    final refresh = refreshToken;
    if (access == null ||
        access.isEmpty ||
        refresh == null ||
        refresh.isEmpty) {
      return null;
    }
    return AuthTokens(accessToken: access, refreshToken: refresh);
  }

  @override
  Future<bool> hasTokens() async => await read() != null;

  @override
  Future<void> clear() async {
    accessToken = null;
    refreshToken = null;
  }
}
