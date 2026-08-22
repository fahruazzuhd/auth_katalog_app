sealed class AppException implements Exception {
  const AppException(this.message);

  final String message;

  @override
  String toString() => message;
}

class NetworkException extends AppException {
  const NetworkException([super.message = 'Tidak ada koneksi internet.']);
}

class ServerException extends AppException {
  const ServerException([super.message = 'Server sedang bermasalah.']);
}

class UnauthorizedException extends AppException {
  const UnauthorizedException([super.message = 'Sesi berakhir. Silakan masuk lagi.']);
}

class AuthException extends AppException {
  const AuthException([super.message = 'Username atau password salah.']);
}
