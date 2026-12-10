sealed class Failure {
  const Failure(this.message);
  final String message;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other.runtimeType == runtimeType &&
          other is Failure &&
          other.message == message;

  @override
  int get hashCode => Object.hash(runtimeType, message);
}

class ServerFailure extends Failure {
  const ServerFailure(super.message);
}

class OfflineFailure extends Failure {
  const OfflineFailure([super.message = 'Đang xem dữ liệu đã lưu (Ngoại tuyến).']);
}

class AuthFailure extends Failure {
  const AuthFailure([super.message = 'Vui lòng đăng nhập lại.']);
}

class CacheFailure extends Failure {
  const CacheFailure([super.message = 'Chưa có dữ liệu đệm cục bộ.']);
}

class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}
