// ============================================================
// FILE: lib/core/errors/failures.dart
// MỤC ĐÍCH: Chuẩn hóa Error Handling và Return Types (Pattern Result)
// ============================================================

abstract class Failure {
  final String message;
  const Failure(this.message);
}

class NetworkFailure extends Failure {
  const NetworkFailure(super.message);
}

class AuthFailure extends Failure {
  const AuthFailure(super.message);
}

class ServerFailure extends Failure {
  const ServerFailure(super.message);
}

class ParseFailure extends Failure {
  const ParseFailure(super.message);
}

class GenericFailure extends Failure {
  const GenericFailure(super.message);
}

/// Helper class để return Result thay vì throw Exception
class Result<S, F extends Failure> {
  final S? success;
  final F? failure;

  const Result.success(this.success) : failure = null;
  const Result.failure(this.failure) : success = null;

  bool get isSuccess => success != null;
  bool get isFailure => failure != null;

  // Lấy data an toàn (mặc định ném exception nếu cố lấy khi đang lỗi)
  S get data => success!;
  F get error => failure!;
}
