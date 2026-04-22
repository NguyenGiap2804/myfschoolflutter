---
name: api-conventions
description: Quy ước gọi API trong Flutter (ApiService, Controller pattern, JSON mapping). Đọc khi: thêm API call mới, tạo controller Dart, xử lý response JSON.
---

# API Conventions — Flutter Side

## ApiService (nguồn duy nhất)

File: `lib/services/api_service.dart`

```dart
class ApiService {
  static const String baseUrl = 'http://10.0.2.2:8080/api';
  // 10.0.2.2 = localhost của máy tính thật nhìn từ Android Emulator

  static Future<http.Response> get(String endpoint) async { ... }
  static Future<http.Response> post(String endpoint, Map<String, dynamic> body) async { ... }
  static Future<http.Response> put(String endpoint, Map<String, dynamic> body) async { ... }
  static Future<http.Response> delete(String endpoint) async { ... }
}
// Tự động inject: Authorization: Bearer <jwt_token>
```

### ❌ KHÔNG làm thế này:
```dart
final response = await http.get(Uri.parse('http://10.0.2.2:8080/api/grades'));
```

### ✅ LUÔN làm thế này:
```dart
final response = await ApiService.get('/grades');
```

## Controller Pattern (Flutter)

Mỗi entity = 1 file chứa Model + Controller cùng nhau:

```dart
// lib/controllers/XxxController.dart

class XxxModel {
  final int xxxID;
  final String name;

  XxxModel({required this.xxxID, required this.name});

  factory XxxModel.fromJson(Map<String, dynamic> json) => XxxModel(
    xxxID: json['xxxID'] ?? 0,     // key phải khớp Java field (camelCase)
    name: json['name'] ?? '',
  );

  Map<String, dynamic> toJson() => {
    'xxxID': xxxID,
    'name': name,
  };
}

class XxxController {
  // GET → trả List hoặc throw Exception
  Future<List<XxxModel>> fetchAll() async {
    try {
      final response = await ApiService.get('/xxx');
      if (response.statusCode == 200) {
        final List<dynamic> list = jsonDecode(response.body);
        return list.map((j) => XxxModel.fromJson(j)).toList();
      }
      throw Exception('Server error: ${response.statusCode}');
    } catch (e) {
      throw Exception('Cannot connect: $e');
    }
  }

  // POST/PUT/DELETE → trả bool
  Future<bool> add(XxxModel item) async {
    try {
      final response = await ApiService.post('/xxx', item.toJson());
      if (response.statusCode == 200) {
        return jsonDecode(response.body)['status'] == 'success';
      }
      return false;
    } catch (e) {
      return false;
    }
  }
}
```

## JSON Key Convention

| Java field | JSON key | Dart field |
|------------|----------|------------|
| `gradeID` | `"gradeID"` | `gradeID` |
| `studentID` | `"studentID"` | `studentID` |
| `subjectCode` | `"subjectCode"` | `subjectCode` |
| `createdAt` | `"createdAt"` | `createdAt` |

> Jackson (Spring) tự động dùng tên getter camelCase → JSON key.
> Dart `fromJson` phải dùng **đúng** key này.

## Response Format

| Action | Spring trả về | Dart parse |
|--------|--------------|-----------|
| GET list | `[{...}, {...}]` | `jsonDecode` → `List<dynamic>` |
| GET single | `{...}` | `jsonDecode` → `Map` |
| POST/PUT/DELETE | `{"status": "success"}` | `result['status'] == 'success'` |
| Lỗi auth | HTTP 401/403 | Redirect login |
| Không tìm thấy | HTTP 404 | `ResponseEntity.notFound()` |
