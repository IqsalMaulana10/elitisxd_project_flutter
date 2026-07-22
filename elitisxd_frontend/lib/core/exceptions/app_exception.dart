/// Custom exceptions for handling application level errors.
class AppException implements Exception {
  final String message;
  final String? prefix;

  AppException(this.message, [this.prefix]);

  @override
  String toString() {
    return "${prefix ?? ''}$message";
  }
}

class NetworkException extends AppException {
  NetworkException(String message) : super(message, "Koneksi Bermasalah: ");
}

class ServerException extends AppException {
  ServerException(String message) : super(message, "Error Server: ");
}

class AuthException extends AppException {
  AuthException(String message) : super(message, "Autentikasi Gagal: ");
}
