---
name: database-schema
description: Schema SQL Server của SchoolDB (bảng, cột, FK, constraints). Đọc khi: thêm/sửa bảng, viết câu SQL, kiểm tra tên cột, debug FK violation.
---

# Database Schema — SchoolDB (SQL Server 2019)

## Tổng quan

```sql
USE SchoolDB;
```

Password cột Users: **`VARCHAR(60)`** — BCrypt hash (60 ký tự cố định).

## Bảng 1: Roles

```sql
CREATE TABLE Roles (
    RoleID      INT           PRIMARY KEY,
    RoleName    VARCHAR(20)   NOT NULL UNIQUE,  -- 'admin', 'student'
    Description NVARCHAR(100) NULL
);
-- Dữ liệu cố định: (1,'admin'), (2,'student')
```

## Bảng 2: Users

```sql
CREATE TABLE Users (
    UserID    INT            IDENTITY(1,1) PRIMARY KEY,
    Phone     VARCHAR(15)    NOT NULL UNIQUE,
    Password  VARCHAR(60)    NOT NULL,          -- BCrypt hash!
    Email     VARCHAR(50)    NULL,
    StudentID VARCHAR(20)    NULL,              -- NULL nếu là admin thuần
    FullName  NVARCHAR(100)  NOT NULL,
    CreatedAt DATETIME       NOT NULL DEFAULT GETDATE()
);
```

## Bảng 3: UserRoles (N:N)

```sql
CREATE TABLE UserRoles (
    UserID  INT NOT NULL,
    RoleID  INT NOT NULL,
    PRIMARY KEY (UserID, RoleID),
    FOREIGN KEY (UserID) REFERENCES Users(UserID) ON DELETE CASCADE,
    FOREIGN KEY (RoleID) REFERENCES Roles(RoleID) ON DELETE CASCADE
);
```

## Bảng 4: Grade

```sql
CREATE TABLE Grade (
    GradeID        INT            IDENTITY(1,1) PRIMARY KEY,
    StudentID      VARCHAR(20)    NOT NULL,
    SubjectCode    VARCHAR(20)    NOT NULL,
    Semester       VARCHAR(10)    NOT NULL CHECK (Semester IN ('Fall','Spring','Summer')),
    AcademicYear   VARCHAR(20)    NOT NULL,      -- VD: '2025-2026'
    Score          DECIMAL(5,2)   NOT NULL CHECK (Score BETWEEN 0 AND 100),
    LetterGrade    VARCHAR(5)     NULL,           -- 'A', 'B+', 'C', ...
    GPA            DECIMAL(3,2)   NULL CHECK (GPA BETWEEN 0 AND 4),
    TeacherRemarks NVARCHAR(500)  NULL,
    CreatedAt      DATETIME       NOT NULL DEFAULT GETDATE(),
    UpdatedAt      DATETIME       NULL
);
-- Index: StudentID, SubjectCode
-- KHÔNG có FK tới Users (StudentID là string reference)
```

## Bảng 5: Subjects

```sql
CREATE TABLE Subjects (
    SubjectCode VARCHAR(20)   PRIMARY KEY,
    SubjectName NVARCHAR(200) NOT NULL,
    Semester    INT           NOT NULL DEFAULT 0  -- 0: tự chọn, 1-9: kỳ học
);
-- Môn phải tồn tại ở đây trước khi insert vào Schedule!
```

## Bảng 6: Schedule

```sql
CREATE TABLE Schedule (
    ScheduleID   INT            IDENTITY(1,1) PRIMARY KEY,
    StudentID    VARCHAR(20)    NOT NULL,
    SubjectCode  VARCHAR(20)    NOT NULL,
    DayOfWeek    INT            NOT NULL CHECK (DayOfWeek BETWEEN 2 AND 7),
    Slot         INT            NOT NULL CHECK (Slot BETWEEN 1 AND 4),
    Room         VARCHAR(20)    NOT NULL,
    Teacher      NVARCHAR(100)  NULL,
    Semester     VARCHAR(10)    NOT NULL DEFAULT 'Spring',
    AcademicYear VARCHAR(20)    NOT NULL DEFAULT '2025-2026',
    CreatedAt    DATETIME       NOT NULL DEFAULT GETDATE(),
    FOREIGN KEY (SubjectCode) REFERENCES Subjects(SubjectCode),
    UNIQUE (StudentID, DayOfWeek, Slot, Semester, AcademicYear)
    -- 1 SV không thể học 2 môn cùng slot cùng ngày
);
```

### Quy ước Slot / DayOfWeek

| Slot | Giờ học |
|------|---------|
| 1 | 7:30 – 9:50 |
| 2 | 10:00 – 12:20 |
| 3 | 12:50 – 15:10 |
| 4 | 15:20 – 17:40 |

| DayOfWeek | Thứ |
|-----------|-----|
| 2 | Thứ Hai |
| 3 | Thứ Ba |
| 4 | Thứ Tư |
| 5 | Thứ Năm |
| 6 | Thứ Sáu |
| 7 | Thứ Bảy |

## Bảng 7: News

```sql
CREATE TABLE News (
    NewsID    INT            IDENTITY(1,1) PRIMARY KEY,
    Title     NVARCHAR(255)  NOT NULL,
    Content   NVARCHAR(MAX)  NOT NULL,
    Author    NVARCHAR(100)  DEFAULT 'Admin',
    CreatedAt DATETIME       DEFAULT GETDATE(),
    Status    NVARCHAR(50)   DEFAULT 'ACTIVE'  -- 'ACTIVE' hoặc 'INACTIVE'
);
```

## Bảng 8: Requests

```sql
CREATE TABLE Requests (
    RequestID     INT            IDENTITY(1,1) PRIMARY KEY,
    StudentID     VARCHAR(20)    NOT NULL,
    Topic         NVARCHAR(100)  NOT NULL,
    Title         NVARCHAR(255)  NOT NULL,
    Content       NVARCHAR(MAX)  NOT NULL,
    Status        NVARCHAR(50)   DEFAULT 'Pending',  -- 'Pending','Approved','Rejected'
    AdminResponse NVARCHAR(MAX)  NULL,
    CreatedAt     DATETIME       DEFAULT GETDATE(),
    UpdatedAt     DATETIME       NULL
);
```

## Thứ tự INSERT (tránh FK violation)

```
1. Roles
2. Users
3. UserRoles      ← sau Users
4. Subjects       ← trước Schedule
5. Grade          ← không FK Subjects, order tự do
6. Schedule       ← sau Subjects (FK SubjectCode)
7. News
8. Requests
```

## Tài khoản mặc định

| Phone | Password gốc | Hash BCrypt | StudentID |
|-------|--------------|------------|-----------|
| 0900000000 | 123456 | `$2a$10$N9qo8uL...` | NULL (admin) |
| 0912345678 | 123456 | `$2a$10$N9qo8uL...` | HE180600 |
| 0923456789 | 123456 | `$2a$10$N9qo8uL...` | HE180601 |
| 0934567890 | 123456 | `$2a$10$N9qo8uL...` | HE180602 |
| 0945678901 | 123456 | `$2a$10$N9qo8uL...` | HE180603 |
| 0956789012 | 123456 | `$2a$10$N9qo8uL...` | HE180604 |

Full hash: `$2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LJZdL17lh7i`

## Lỗi SQL thường gặp

| Lỗi | Nguyên nhân | Fix |
|-----|-------------|-----|
| `String truncated` | Cột quá ngắn | Tăng `VARCHAR(N)` |
| `FK constraint Users` | INSERT UserRoles khi User chưa tồn tại | Đúng thứ tự INSERT |
| `FK constraint Subjects` | INSERT Schedule với SubjectCode chưa có | Thêm vào Subjects trước |
| `UNIQUE KEY violation` | Trùng (StudentID, DayOfWeek, Slot, Semester, Year) | Kiểm tra duplicate INSERT |
