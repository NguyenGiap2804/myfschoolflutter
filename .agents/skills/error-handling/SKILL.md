---
name: error-handling
description: Conventions xử lý các lỗi (Exceptions/Failures) thông qua Result pattern trong Flutter và hiển thị lỗi lên UI. Bắt buộc dùng skill này mỗi khi bạn viết đoạn mã có thể văng lỗi, gọi API, thiết kế try/catch, xử lý lỗi parse data, hoặc giải quyết fix bug liên quan đến việc app crash.
---

# Error Handling — MyFSchools

Hệ thống bắt lỗi thông qua `Failures` (nằm trong `lib/core/errors/failures.dart`) kết hợp với `Result` pattern để tránh văng `Exception` làm sập app (crash).

## 1. Phân loại Failure

Mọi lỗi đều kế thừa từ `Failure`. Tùy theo nơi xảy ra lỗi:

- `NetworkFailure` -> Lỗi do rớt mạng, không thể kết nối server.
- `AuthFailure` -> Token hết hạn, sai thông tin đăng nhập.
- `ServerFailure` -> Lỗi 500 từ Spring Boot hoặc 404 Not Found.
- `ParseFailure` -> Không thể parse được file JSON / mapping lỗi.
- `GenericFailure` -> Lỗi không xác định.

## 2. Sử dụng Result Pattern ở Controller

**Đừng ném Exception** trong Controller (nếu có thể), hãy bắt `try/catch` và trả về `Result<T, Failure>`. Dữ liệu thành công sẽ lấy từ `success`, lỗi nằm ở `failure`.

**Ví dụ `XxxController.dart`:**

```dart
import '../core/errors/failures.dart';

Future<Result<List<XxxModel>, Failure>> fetchAll() async {
  try {
    final response = await ApiService.get('/xxx');
    if (response.statusCode == 200) {
      final list = // ... parse list từ JSON ...
      return Result.success(list);
    } else {
      return Result.failure(ServerFailure('Lỗi server: ${response.statusCode}'));
    }
  } catch (e) {
    if (e is SocketException) {
      return const Result.failure(NetworkFailure('Không có kết nối mạng'));
    }
    return Result.failure(GenericFailure('Có lỗi xảy ra: $e'));
  }
}
```

## 3. Xử lý trên UI (Flutter Screen)

StatefulWidget (Screen) chỉ việc gọi API, kiểm tra `result.isSuccess` hoặc `result.isFailure` để xử lý.

```dart
Future<void> _loadItems() async {
  final result = await controller.fetchAll();

  if (mounted) {
    if (result.isSuccess) {
      setState(() { _items = result.data; });
    } else {
      // Hiển thị thông báo lỗi chuẩn trên màn hình
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.error.message),
          backgroundColor: AppColors.danger, // dùng AppColors.danger!
        ),
      );
    }
  }
}
```
