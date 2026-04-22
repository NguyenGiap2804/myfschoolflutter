# Kết nối Flutter ↔ Spring Boot ↔ SQL Server

## 1. SQL Server — Tạo bảng dữ liệu

Mở SSMS, chạy SQL để tạo bảng:

```sql
CREATE TABLE Users (
    UserID      INT IDENTITY(1,1) PRIMARY KEY,
    Email       VARCHAR(50)  NOT NULL UNIQUE,
    Password    VARCHAR(50)  NOT NULL,
    StudentID   VARCHAR(20)  NULL,
    FullName    NVARCHAR(100) NOT NULL,
    Role        VARCHAR(10)  NOT NULL DEFAULT 'student'
);
```

---

## 2. Spring Boot — Kết nối SQL Server

File `application.properties` cấu hình kết nối JDBC:

```properties
spring.datasource.url=jdbc:sqlserver://localhost:1435;databaseName=SchoolDB;encrypt=true;trustServerCertificate=true
spring.datasource.username=sa
spring.datasource.password=YourPassword123
spring.datasource.driver-class-name=com.microsoft.sqlserver.jdbc.SQLServerDriver
```

File `pom.xml` cần thêm dependency:

```xml
<dependency>
    <groupId>com.microsoft.sqlserver</groupId>
    <artifactId>mssql-jdbc</artifactId>
    <scope>runtime</scope>
</dependency>
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-jdbc</artifactId>
</dependency>
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-web</artifactId>
</dependency>
```

---

## 3. Spring Boot — Model (ánh xạ bảng SQL → Java Object)

```java
package com.school.model;

public class User {
    private int userID;
    private String email;
    private String password;
    private String studentID;
    private String fullName;
    private String role;

    // Getter + Setter cho từng field
    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email; }
    // ... tương tự cho các field khác
}
```

---

## 4. Spring Boot — DAO (truy vấn database)

DAO dùng `JdbcTemplate` để chạy SQL. Spring tự inject `JdbcTemplate` dựa trên `application.properties`.

```java
package com.school.dao;

@Repository
public class UserDao {
    @Autowired
    private JdbcTemplate jdbcTemplate;

    public User findByEmailAndPassword(String email, String password) {
        String sql = "SELECT * FROM Users WHERE Email = ? AND Password = ?";
        List<User> results = jdbcTemplate.query(sql,
                new BeanPropertyRowMapper<>(User.class), email, password);
        return results.isEmpty() ? null : results.get(0);
    }
}
```

Giải thích:
- `?` = placeholder, Spring tự thế giá trị vào (chống SQL Injection)
- `BeanPropertyRowMapper` = tự map cột SQL vào field Java (Email → email, StudentID → studentID)

---

## 5. Spring Boot — Controller (nhận HTTP request, trả JSON)

Controller là cầu nối giữa Flutter và Database. Nó nhận HTTP request, gọi DAO lấy dữ liệu, rồi trả JSON.

```java
package com.school.controller;

@RestController
@CrossOrigin("*")
@RequestMapping("/api/auth")
public class AuthController {
    @Autowired
    private UserDao userDao;

    @PostMapping("/login")
    public ResponseEntity<Map<String, String>> login(@RequestBody Map<String, String> body) {
        String email = body.get("email");
        String password = body.get("password");

        User user = userDao.findByEmailAndPassword(email, password);

        if (user != null) {
            Map<String, String> result = new HashMap<>();
            result.put("status", "success");
            result.put("studentId", user.getStudentID());
            result.put("fullName", user.getFullName());
            result.put("role", user.getRole());
            return ResponseEntity.ok(result);       // → 200 + JSON
        } else {
            Map<String, String> err = new HashMap<>();
            err.put("status", "failed");
            err.put("message", "Sai tài khoản hoặc mật khẩu");
            return ResponseEntity.status(401).body(err); // → 401
        }
    }
}
```

Giải thích:
- `@RestController` = class này xử lý HTTP và trả JSON
- `@CrossOrigin("*")` = cho phép Flutter gọi (tránh lỗi CORS)
- `@PostMapping("/login")` = xử lý POST /api/auth/login
- `@RequestBody` = Spring tự parse JSON body thành Map
- `ResponseEntity.ok(result)` = Spring tự chuyển Map → JSON nhờ Jackson

---

## 6. Flutter — Gọi API Spring Boot bằng http package

File `pubspec.yaml` cần thêm:

```yaml
dependencies:
  http: ^1.1.0
```

Flutter Controller gửi HTTP request và parse JSON response:

```dart
import 'dart:convert';
import 'package:http/http.dart' as http;

class AuthController {
  // 10.0.2.2 = localhost khi chạy Android Emulator
  static const String _baseUrl = 'http://10.0.2.2:8080/api/auth';

  Future<AuthResult> login(String email, String password) async {
    // GỬI request
    final response = await http.post(
      Uri.parse('$_baseUrl/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );

    // NHẬN response
    final data = jsonDecode(response.body); // JSON → Map

    if (response.statusCode == 200) {
      return AuthResult(
        success: true,
        studentId: data['studentId'],
        fullName: data['fullName'],
        role: data['role'],
      );
    } else {
      return AuthResult(success: false, message: data['message']);
    }
  }
}
```

---

## 7. Flutter — Dùng kết quả API trên UI

```dart
// Gọi login
final result = await authController.login(email, password);

// Kiểm tra kết quả
if (result.success) {
  // Thành công → chuyển màn hình, truyền studentId
  Navigator.pushReplacement(context,
    MaterialPageRoute(builder: (_) => HomeWrapperScreen(
      studentId: result.studentId,
      fullName: result.fullName,
      email: result.email,
    )),
  );
} else {
  // Thất bại → hiện lỗi
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(result.message)),
  );
}
```

---

## Tóm lại luồng đi - về

```
CHIỀU ĐI (Request):
Flutter UI → Flutter Controller (http.post) → Spring Boot Controller → DAO (JdbcTemplate) → SQL Server

CHIỀU VỀ (Response):
SQL Server → DAO (List<User>) → Spring Boot Controller (Map → JSON) → Flutter Controller (jsonDecode) → Flutter UI
```
