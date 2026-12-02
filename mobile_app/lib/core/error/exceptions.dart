class ServerException implements Exception {
  const ServerException(this.message, {this.statusCode});
  final String message;
  final int? statusCode;

  @override
  String toString() => 'ServerException($statusCode): $message';
}

class OfflineException implements Exception {
  const OfflineException([this.message = 'Không có kết nối Internet.']);
  final String message;
}

class AuthException implements Exception {
  const AuthException([this.message = 'Phiên đăng nhập đã hết hạn.']);
  final String message;
}

class CacheException implements Exception {
  const CacheException([this.message = 'Chưa có dữ liệu đệm cục bộ.']);
  final String message;
}

class ValidationException implements Exception {
  const ValidationException(this.message);
  final String message;
}
