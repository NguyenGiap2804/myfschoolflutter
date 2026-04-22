-- ============================================================
-- FILE: Users.sql
-- MỤC ĐÍCH: Tạo bảng Users + dữ liệu mẫu + thêm điểm cho 5 SV
-- ĐĂNG NHẬP BẰNG SỐ ĐIỆN THOẠI
-- CHẠY: Trong SSMS trên database SchoolDB
-- ============================================================

USE SchoolDB;
GO

-- Xóa bảng cũ nếu có
IF OBJECT_ID('dbo.Users', 'U') IS NOT NULL
    DROP TABLE dbo.Users;
GO

CREATE TABLE Users (
    UserID      INT           IDENTITY(1,1) PRIMARY KEY,
    Phone       VARCHAR(15)   NOT NULL UNIQUE,
    Password    VARCHAR(50)   NOT NULL,
    Email       VARCHAR(50)   NULL,
    StudentID   VARCHAR(20)   NULL,
    FullName    NVARCHAR(100) NOT NULL,
    Role        VARCHAR(10)   NOT NULL DEFAULT 'student'
        CONSTRAINT CK_Users_Role CHECK (Role IN ('admin', 'student')),
    CreatedAt   DATETIME      NOT NULL DEFAULT GETDATE()
);
GO

-- ================ INSERT 6 TÀI KHOẢN ================
INSERT INTO Users (Phone, Password, Email, StudentID, FullName, Role) VALUES
    ('0900000000', '123456', 'admin@fpt.edu.vn',           NULL,       N'Nguyễn Xuân Nguyên Giáp', 'admin'),
    ('0912345678', '123456', 'giapnxnhe180600@fpt.edu.vn', 'HE180600', N'Nguyễn Xuân Nguyên Giáp', 'student'),
    ('0923456789', '123456', 'anhtvhe180601@fpt.edu.vn',   'HE180601', N'Trần Văn Anh',            'student'),
    ('0934567890', '123456', 'linhntthe180602@fpt.edu.vn', 'HE180602', N'Nguyễn Thị Thuỳ Linh',    'student'),
    ('0945678901', '123456', 'ducdmhe180603@fpt.edu.vn',   'HE180603', N'Đỗ Minh Đức',             'student'),
    ('0956789012', '123456', 'hoanglmhe180604@fpt.edu.vn', 'HE180604', N'Lê Minh Hoàng',           'student');
GO

-- ================ THÊM ĐIỂM MẪU CHO 5 SV ================
DELETE FROM Grade;
GO
DBCC CHECKIDENT ('Grade', RESEED, 0);
GO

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

SELECT * FROM Users;
SELECT * FROM Grade ORDER BY StudentID, SubjectCode;
GO
