import 'app_exception.dart';

enum ErrorKind { offline, server, other }

class DisplayError {
  const DisplayError({
    required this.kind,
    required this.title,
    required this.message,
  });

  final ErrorKind kind;
  final String title;
  final String message;

  bool get isOffline => kind == ErrorKind.offline;

  factory DisplayError.of(Object error) {
    if (error is NetworkException) {
      return DisplayError(
        kind: ErrorKind.offline,
        title: 'Tidak ada koneksi internet',
        message: error.message,
      );
    }
    if (error is ServerException) {
      return DisplayError(
        kind: ErrorKind.server,
        title: 'Server sedang bermasalah',
        message: error.message,
      );
    }
    if (error is AppException) {
      return DisplayError(
        kind: ErrorKind.other,
        title: 'Terjadi kesalahan',
        message: error.message,
      );
    }
    return DisplayError(
      kind: ErrorKind.other,
      title: 'Terjadi kesalahan',
      message: error.toString(),
    );
  }
}

String userFacingMessage(Object error) => DisplayError.of(error).message;
