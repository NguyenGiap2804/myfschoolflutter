-- ============================================================
-- FILE: SchoolDB_Full.sql
-- MỤC ĐÍCH: Script tạo TOÀN BỘ database cho hệ thống MyFSchools
--           Gồm 4 bảng: Roles, Users, UserRoles, Grade
-- DBMS: SQL Server 2019
-- CHẠY: Trong SSMS
-- ============================================================

USE SchoolDB;
GO

-- ============================================================
-- XÓA BẢNG CŨ (theo thứ tự: bảng con trước, bảng cha sau)
-- Phải xóa bảng có FK trước, không thì lỗi
-- ============================================================
IF OBJECT_ID('dbo.UserRoles', 'U') IS NOT NULL DROP TABLE dbo.UserRoles;
IF OBJECT_ID('dbo.Grade', 'U') IS NOT NULL DROP TABLE dbo.Grade;
IF OBJECT_ID('dbo.Users', 'U') IS NOT NULL DROP TABLE dbo.Users;
IF OBJECT_ID('dbo.Roles', 'U') IS NOT NULL DROP TABLE dbo.Roles;
GO

-- ============================================================
-- BẢNG 1: Roles
-- Lưu danh sách vai trò trong hệ thống
-- ============================================================
CREATE TABLE Roles (
    RoleID      INT           PRIMARY KEY,
    RoleName    VARCHAR(20)   NOT NULL UNIQUE,    -- 'admin', 'student'
    Description NVARCHAR(100) NULL                -- Mô tả vai trò
);
GO

-- ============================================================
-- BẢNG 2: Users
-- Lưu tài khoản người dùng, đăng nhập bằng SĐT
-- ============================================================
CREATE TABLE Users (
    UserID    INT            IDENTITY(1,1) PRIMARY KEY,
    Phone     VARCHAR(15)    NOT NULL UNIQUE,       -- SĐT đăng nhập
    Password  VARCHAR(50)    NOT NULL,
    Email     VARCHAR(50)    NULL,                   -- Email FPT (optional)
    StudentID VARCHAR(20)    NULL,                   -- Mã SV (NULL nếu admin)
    FullName  NVARCHAR(100)  NOT NULL,
    CreatedAt DATETIME       NOT NULL DEFAULT GETDATE()
);
GO

-- ============================================================
-- BẢNG 3: UserRoles (bảng trung gian - quan hệ N:N)
-- 1 User có thể có nhiều Role
-- 1 Role có thể gán cho nhiều User
-- Khóa chính kép: (UserID, RoleID)
-- ============================================================
CREATE TABLE UserRoles (
    UserID  INT  NOT NULL,
    RoleID  INT  NOT NULL,

    -- Khóa chính kép
    PRIMARY KEY (UserID, RoleID),

    -- Khóa ngoại → Users
    CONSTRAINT FK_UserRoles_Users
        FOREIGN KEY (UserID) REFERENCES Users(UserID)
        ON DELETE CASCADE,

    -- Khóa ngoại → Roles
    CONSTRAINT FK_UserRoles_Roles
        FOREIGN KEY (RoleID) REFERENCES Roles(RoleID)
        ON DELETE CASCADE
);
GO

-- ============================================================
-- BẢNG 4: Grade (điểm số)
-- Liên kết với Users qua StudentID
-- ============================================================
CREATE TABLE Grade (
    GradeID        INT            IDENTITY(1,1) PRIMARY KEY,
    StudentID      VARCHAR(20)    NOT NULL,          -- Mã SV
    SubjectCode    VARCHAR(20)    NOT NULL,          -- Mã môn học
    Semester       VARCHAR(10)    NOT NULL
                   CONSTRAINT CK_Grade_Semester
                   CHECK (Semester IN ('Fall', 'Spring', 'Summer')),
    AcademicYear   VARCHAR(20)    NOT NULL,           -- 2025-2026
    Score          DECIMAL(5,2)   NOT NULL
                   CONSTRAINT CK_Grade_Score
                   CHECK (Score >= 0.00 AND Score <= 100.00),
    LetterGrade    VARCHAR(5)     NULL,               -- A, B+, C...
    GPA            DECIMAL(3,2)   NULL
                   CONSTRAINT CK_Grade_GPA
                   CHECK (GPA IS NULL OR (GPA >= 0.00 AND GPA <= 4.00)),
    TeacherRemarks NVARCHAR(500)  NULL,
    CreatedAt      DATETIME       NOT NULL DEFAULT GETDATE(),
    UpdatedAt      DATETIME       NULL
);
GO

-- Index tăng tốc truy vấn
CREATE INDEX IX_Grade_StudentID ON Grade(StudentID);
CREATE INDEX IX_Grade_SubjectCode ON Grade(SubjectCode);
GO


-- ============================================================
--                    INSERT DỮ LIỆU MẪU
-- ============================================================

-- ========== 1. ROLES ==========
INSERT INTO Roles (RoleID, RoleName, Description) VALUES
    (1, 'admin',   N'Quản trị viên hệ thống'),
    (2, 'student', N'Sinh viên FPT University');
GO

-- ========== 2. USERS (6 tài khoản) ==========
-- Đăng nhập bằng SĐT + Password
INSERT INTO Users (Phone, Password, Email, StudentID, FullName) VALUES
    ('0900000000', '123456', 'admin@fpt.edu.vn',           NULL,       N'Nguyễn Xuân Nguyên Giáp'),
    ('0912345678', '123456', 'giapnxnhe180600@fpt.edu.vn', 'HE180600', N'Nguyễn Xuân Nguyên Giáp'),
    ('0923456789', '123456', 'anhtvhe180601@fpt.edu.vn',   'HE180601', N'Trần Văn Anh'),
    ('0934567890', '123456', 'linhntthe180602@fpt.edu.vn', 'HE180602', N'Nguyễn Thị Thuỳ Linh'),
    ('0945678901', '123456', 'ducdmhe180603@fpt.edu.vn',   'HE180603', N'Đỗ Minh Đức'),
    ('0956789012', '123456', 'hoanglmhe180604@fpt.edu.vn', 'HE180604', N'Lê Minh Hoàng');
GO

-- ========== 3. USERROLES (gán role cho user) ==========
-- User 1 (Admin Giáp): vừa admin VỪA student
INSERT INTO UserRoles (UserID, RoleID) VALUES (1, 1);  -- admin
INSERT INTO UserRoles (UserID, RoleID) VALUES (1, 2);  -- student

-- User 2-6: chỉ là student
INSERT INTO UserRoles (UserID, RoleID) VALUES (2, 2);  -- Giáp  → student
INSERT INTO UserRoles (UserID, RoleID) VALUES (3, 2);  -- Anh   → student
INSERT INTO UserRoles (UserID, RoleID) VALUES (4, 2);  -- Linh  → student
INSERT INTO UserRoles (UserID, RoleID) VALUES (5, 2);  -- Đức   → student
INSERT INTO UserRoles (UserID, RoleID) VALUES (6, 2);  -- Hoàng → student
GO

-- ========== 4. GRADE (điểm mẫu cho 5 SV) ==========

-- Giáp HE180600 (SE) - 4 môn
INSERT INTO Grade (StudentID, SubjectCode, Semester, AcademicYear, Score, LetterGrade, GPA, TeacherRemarks) VALUES
    ('HE180600', 'PRM393',  'Spring', '2025-2026', 92.00, 'A',  4.0, N'Excellent mobile app project.'),
    ('HE180600', 'SWP391',  'Spring', '2025-2026', 85.00, 'A-', 3.7, N'Good teamwork and presentation.'),
    ('HE180600', 'SWR302',  'Fall',   '2025-2026', 78.00, 'B+', 3.3, N'Good requirements analysis.'),
    ('HE180600', 'JPD113',  'Fall',   '2025-2026', 88.50, 'B+', 3.3, N'Great improvement in Japanese.');
GO

-- Anh HE180601 (SE) - 3 môn
INSERT INTO Grade (StudentID, SubjectCode, Semester, AcademicYear, Score, LetterGrade, GPA, TeacherRemarks) VALUES
    ('HE180601', 'PRM393',  'Spring', '2025-2026', 75.00, 'B',  3.0, N'Needs more practice with Flutter.'),
    ('HE180601', 'SWP391',  'Spring', '2025-2026', 91.00, 'A',  4.0, N'Outstanding project leader.'),
    ('HE180601', 'SWR302',  'Fall',   '2025-2026', 66.50, 'C+', 2.3, N'Should improve documentation.');
GO

-- Linh HE180602 (IA) - 3 môn
INSERT INTO Grade (StudentID, SubjectCode, Semester, AcademicYear, Score, LetterGrade, GPA, TeacherRemarks) VALUES
    ('HE180602', 'MAS291',  'Spring', '2025-2026', 96.00, 'A',  4.0, N'Exceptional data analysis skills.'),
    ('HE180602', 'AIG202',  'Spring', '2025-2026', 82.00, 'B+', 3.3, N'Good understanding of AI concepts.'),
    ('HE180602', 'PRN212',  'Fall',   '2025-2026', 71.00, 'B-', 2.7, N'Average performance in C#.');
GO

-- Đức HE180603 (SE) - 3 môn
INSERT INTO Grade (StudentID, SubjectCode, Semester, AcademicYear, Score, LetterGrade, GPA, TeacherRemarks) VALUES
    ('HE180603', 'PRM393',  'Spring', '2025-2026', 58.00, 'D+', 1.7, N'Needs significant improvement.'),
    ('HE180603', 'SWP391',  'Spring', '2025-2026', 72.00, 'B-', 2.7, N'Decent teamwork skills.'),
    ('HE180603', 'IOT102',  'Fall',   '2025-2026', 81.00, 'B+', 3.3, N'Good IoT project implementation.');
GO

-- Hoàng HE180604 (IA) - 3 môn
INSERT INTO Grade (StudentID, SubjectCode, Semester, AcademicYear, Score, LetterGrade, GPA, TeacherRemarks) VALUES
    ('HE180604', 'MAS291',  'Spring', '2025-2026', 89.00, 'B+', 3.3, N'Strong statistical foundation.'),
    ('HE180604', 'AIG202',  'Spring', '2025-2026', 94.00, 'A',  4.0, N'Best AI project in class.'),
    ('HE180604', 'DBI202',  'Fall',   '2025-2026', 77.00, 'B+', 3.3, N'Good database design skills.');
GO


-- ============================================================
--                    KIỂM TRA KẾT QUẢ
-- ============================================================

PRINT '=== ROLES ===';
SELECT * FROM Roles;

PRINT '=== USERS ===';
SELECT * FROM Users;

PRINT '=== USERROLES (ai co role gi) ===';
SELECT u.FullName, u.Phone, r.RoleName
FROM UserRoles ur
JOIN Users u ON ur.UserID = u.UserID
JOIN Roles r ON ur.RoleID = r.RoleID
ORDER BY u.UserID;

PRINT '=== GRADE ===';
SELECT * FROM Grade ORDER BY StudentID, SubjectCode;
GO
