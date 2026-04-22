---
name: add-feature
description: Checklist đầy đủ để thêm một tính năng mới end-to-end (DB → Backend → Flutter). Đọc khi: bắt đầu implement một feature mới hoàn toàn.
---

# Add Feature — End-to-End Checklist

## Ví dụ: thêm tính năng "Attendance" (điểm danh)

---

## Bước 1 — Database (SQL Server)

```sql
-- Thêm bảng mới vào SchoolDB_Full.sql
-- (ngay sau các DROP TABLE hiện có)
IF OBJECT_ID('dbo.Attendance', 'U') IS NOT NULL DROP TABLE dbo.Attendance;

CREATE TABLE Attendance (
    AttendanceID  INT           IDENTITY(1,1) PRIMARY KEY,
    StudentID     VARCHAR(20)   NOT NULL,
    SubjectCode   VARCHAR(20)   NOT NULL,
    Date          DATE          NOT NULL,
    Status        NVARCHAR(20)  NOT NULL DEFAULT 'Present', -- 'Present','Absent','Late'
    Note          NVARCHAR(500) NULL,
    CreatedAt     DATETIME      NOT NULL DEFAULT GETDATE(),
    FOREIGN KEY (SubjectCode) REFERENCES Subjects(SubjectCode)
);

CREATE INDEX IX_Attendance_StudentID ON Attendance(StudentID);
```

> ⚠️ Thêm DROP ở đầu file, CREATE đúng thứ tự FK.  
> Chạy lại toàn bộ `SchoolDB_Full.sql` trong SSMS sau khi sửa.

---

## Bước 2 — Model Java

File: `src/main/java/com/school/model/Attendance.java`

```java
public class Attendance {
    private int attendanceID;
    private String studentID;
    private String subjectCode;
    private String date;
    private String status;
    private String note;

    // getter + setter cho tất cả fields
}
```

---

## Bước 3 — DAO Java

File: `src/main/java/com/school/dao/AttendanceDao.java`

```java
@Repository
public class AttendanceDao {
    @Autowired
    private JdbcTemplate jdbcTemplate;

    public List<Attendance> getByStudent(String studentId) { ... }
    public int insert(Attendance a) { ... }
    public int update(Attendance a) { ... }
    public int delete(int id) { ... }
}
```

---

## Bước 4 — Controller Java

File: `src/main/java/com/school/controller/AttendanceController.java`

```java
@RestController
@RequestMapping("/api/attendance")
// Không có @CrossOrigin — đã tập trung trong SecurityConfig
public class AttendanceController {

    @GetMapping("/student/{studentId}")
    public List<Attendance> getByStudent(@PathVariable String studentId) { ... }

    @PostMapping
    @PreAuthorize("hasRole('ADMIN')")
    public Map<String, String> add(@RequestBody Attendance a) { ... }

    @PutMapping("/{id}")
    @PreAuthorize("hasRole('ADMIN')")
    public Map<String, String> update(@PathVariable int id, @RequestBody Attendance a) { ... }

    @DeleteMapping("/{id}")
    @PreAuthorize("hasRole('ADMIN')")
    public Map<String, String> delete(@PathVariable int id) { ... }
}
```

---

## Bước 5 — SecurityConfig (nếu cần rule đặc biệt)

Trong `SecurityConfig.filterChain()`, thêm nếu URL mới cần rule khác mặc định:

```java
.requestMatchers("/api/attendance/**").authenticated()
```

> Nếu đã có `.anyRequest().authenticated()` ở cuối thì không cần thêm.

---

## Bước 6 — Controller Dart (Model + Controller)

File: `lib/controllers/AttendanceController.dart`

```dart
class AttendanceModel {
  final int attendanceID;
  final String studentID;
  final String subjectCode;
  final String date;
  final String status;

  AttendanceModel({ required this.attendanceID, ... });

  factory AttendanceModel.fromJson(Map<String, dynamic> json) => AttendanceModel(
    attendanceID: json['attendanceID'] ?? 0,
    studentID: json['studentID'] ?? '',
    subjectCode: json['subjectCode'] ?? '',
    date: json['date']?.toString() ?? '',
    status: json['status'] ?? 'Present',
  );

  Map<String, dynamic> toJson() => {
    'studentID': studentID,
    'subjectCode': subjectCode,
    'date': date,
    'status': status,
  };
}

class AttendanceController {
  Future<List<AttendanceModel>> fetchByStudent(String studentId) async {
    final response = await ApiService.get('/attendance/student/$studentId');
    if (response.statusCode == 200) {
      final List<dynamic> list = jsonDecode(response.body);
      return list.map((j) => AttendanceModel.fromJson(j)).toList();
    }
    throw Exception('Error ${response.statusCode}');
  }

  Future<bool> add(AttendanceModel a) async {
    final response = await ApiService.post('/attendance', a.toJson());
    if (response.statusCode == 200) {
      return jsonDecode(response.body)['status'] == 'success';
    }
    return false;
  }
}
```

---

## Bước 7 — Screen Flutter

File: `lib/screens/attendance_screen.dart`

```dart
class AttendanceScreen extends StatefulWidget {
  final String studentId;
  const AttendanceScreen({super.key, required this.studentId});
  @override State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  // fetch + hiển thị data
  // Xem flutter-screens skill để biết template đầy đủ
}
```

---

## Bước 8 — Thêm vào Navigation

Trong `home_page.dart` (student) hoặc `admin_home_page.dart`:

```dart
_featureCard(context, Icons.how_to_reg_rounded, 'Điểm danh',
    const Color(0xFF1ABC9C), () {
  Navigator.push(context,
      MaterialPageRoute(builder: (_) => AttendanceScreen(studentId: widget.studentId)));
}),
```

---

## Checklist tổng hợp

- [ ] Thêm bảng vào `SchoolDB_Full.sql` (DROP + CREATE + INDEX)
- [ ] Chạy lại SQL script trong SSMS
- [ ] Tạo `Model.java`
- [ ] Tạo `XxxDao.java`
- [ ] Tạo `XxxController.java` (không @CrossOrigin, có @PreAuthorize admin)
- [ ] Cập nhật `SecurityConfig` nếu cần
- [ ] Tạo `XxxController.dart` (Model + Controller)
- [ ] Tạo `XxxScreen.dart`
- [ ] Thêm route vào `home_page.dart` / `admin_home_page.dart`
- [ ] Test trên Emulator (Spring Boot + SSMS phải đang chạy)
