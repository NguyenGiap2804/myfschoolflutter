---
name: auth-flow
description: Luồng xác thực JWT của hệ thống MyFSchools (login, token, role). Đọc khi: thêm/sửa logic đăng nhập, xử lý token, phân quyền role.
---

# Auth Flow — MyFSchools

## Luồng hoạt động

```
1. Flutter gửi POST /api/auth/login
   body: { "phone": "0912345678", "password": "123456" }

2. Spring Boot:
   - Tìm user theo phone (UserDao)
   - BCrypt.matches(rawPassword, storedHash) → xác thực
   - Sinh JWT: { sub: phone, roles: ["admin","student"], exp: ... }
   - Trả về: { status, token, phone, email, studentId, fullName, roles }

3. Flutter:
   - Lưu token vào SharedPreferences key = 'jwt_token'
   - Với mọi request tiếp theo: header "Authorization: Bearer <token>"

4. Spring JwtAuthFilter:
   - Parse Bearer token → lấy phone + roles
   - Tạo authorities: ROLE_ADMIN, ROLE_STUDENT
   - Đặt vào SecurityContext

5. @PreAuthorize("hasRole('ADMIN')") kiểm tra authority
```

## Flutter — AuthController.dart

```dart
class AuthController {
  // KHÔNG hardcode URL — dùng ApiService.baseUrl
  static String get _authBase => '${ApiService.baseUrl}/auth';

  Future<AuthResult> login(String phone, String password) async {
    final response = await http.post(
      Uri.parse('$_authBase/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'phone': phone, 'password': password}),
    );
    // Parse roles từ chuỗi "admin,student" → ['admin','student']
    final rolesString = data['roles'] ?? '';
    final rolesList = rolesString.toString().split(',')
        .where((r) => r.isNotEmpty).toList();
    // Lưu token
    await prefs.setString('jwt_token', tokenStr);
  }
}

class AuthResult {
  final bool success;
  final List<String> roles;  // ["admin","student"]
  final String token;
  // ...
  bool get isAdmin => roles.contains('admin');
  bool get isStudent => roles.contains('student');
}
```

## Spring Boot — AuthController.java

```java
@PostMapping("/login")
public ResponseEntity<Map<String, String>> login(@RequestBody Map<String, String> body) {
    User user = userDao.findByPhoneAndPassword(phone, password);
    if (user != null) {
        String token = jwtUtils.generateToken(user.getPhone(), user.getRoles());
        // Trả roles dạng "admin,student" — Flutter sẽ split(',')
        result.put("roles", String.join(",", rolesList));
        result.put("token", token);
        return ResponseEntity.ok(result);
    }
    return ResponseEntity.status(401).body(err);
}
```

## Password — BCrypt

- DB lưu hash `$2a$10$...` trong cột `Password VARCHAR(60)`
- **KHÔNG** so sánh plaintext trong SQL
- Verify: `passwordEncoder.matches(rawPassword, storedHash)`
- Hash của `'123456'`: `$2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LJZdL17lh7i`

## Điều hướng sau login

```dart
if (result.hasMultipleRoles) {
  // hiện dialog chọn role
} else if (result.isAdmin) {
  // → AdminHomePage
} else {
  // → HomePage(studentId, fullName, email)
}
```
