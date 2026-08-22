import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/error/app_exception.dart';
import '../../data/auth/auth_repository.dart';
import '../../data/auth/session_expired.dart';
import 'auth_state.dart';

class AuthNotifier extends Notifier<AuthState> {
  @override
  AuthState build() {
    ref.listen<int>(sessionExpiredTickProvider, (previous, next) {
      if (previous != next) {
        state = const AuthState(status: AuthStatus.unauthenticated);
      }
    });
    _restoreSession();
    return const AuthState(status: AuthStatus.unknown);
  }

  Future<void> _restoreSession() async {
    final hasSession = await ref.read(authRepositoryProvider).hasSession();
    state = AuthState(
      status: hasSession
          ? AuthStatus.authenticated
          : AuthStatus.unauthenticated,
    );
  }

  Future<void> login({
    required String username,
    required String password,
  }) async {
    state = state.copyWith(isSubmitting: true, clearError: true);

    try {
      final profile = await ref
          .read(authRepositoryProvider)
          .login(username: username, password: password);
      state = AuthState(status: AuthStatus.authenticated, profile: profile);
    } on AppException catch (error) {
      state = AuthState(
        status: AuthStatus.unauthenticated,
        errorMessage: error.message,
      );
    } catch (_) {
      state = const AuthState(
        status: AuthStatus.unauthenticated,
        errorMessage: 'Login gagal. Coba lagi.',
      );
    }
  }

  Future<void> logout() async {
    await ref.read(authRepositoryProvider).clearSession();
    state = const AuthState(status: AuthStatus.unauthenticated);
  }
}

final authProvider = NotifierProvider<AuthNotifier, AuthState>(
  AuthNotifier.new,
);
