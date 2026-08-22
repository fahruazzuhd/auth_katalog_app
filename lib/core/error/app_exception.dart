sealed class AppException implements Exception {
  const AppException(this.message);

  final String message;

  @override
  String toString() => message;
}

class NetworkException extends AppException {
  const NetworkException([
    super.message = 'Periksa Wi-Fi atau data seluler, lalu coba lagi.',
  ]);
}

class ServerException extends AppException {
  const ServerException([
    super.message = 'Coba lagi beberapa saat. Kalau berlanjut, server mungkin down.',
  ]);
}

class UnauthorizedException extends AppException {
  const UnauthorizedException([super.message = 'Sesi berakhir. Silakan masuk lagi.']);
}

class AuthException extends AppException {
  const AuthException([super.message = 'Username atau password salah.']);
}
