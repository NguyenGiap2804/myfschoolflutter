-- ============================================================
-- FILE: Grade.sql
-- MỤC ĐÍCH: Script SQL tạo bảng Grade cho hệ thống học sinh THPT
--            chuẩn quốc tế (theo chuẩn GPA Mỹ/IB phổ biến toàn cầu)
-- DBMS: SQL Server 2019
-- Cách dùng: Chạy trong SQL Server Management Studio (SSMS)
--            trên database SchoolDB (CREATE DATABASE SchoolDB trước)
-- ============================================================

USE SchoolDB; -- Chọn đúng database
GO

-- Xóa bảng cũ nếu có (tiện cho lần chạy lại khi dev)
IF OBJECT_ID('dbo.Grade', 'U') IS NOT NULL
    DROP TABLE dbo.Grade;
GO

CREATE TABLE Grade (
    -- ---- Khóa chính ----
    -- IDENTITY(1,1): SQL Server tự sinh, bắt đầu từ 1, mỗi lần +1
    -- PRIMARY KEY: Đảm bảo GradeID là duy nhất trong bảng
    GradeID       INT           IDENTITY(1,1) PRIMARY KEY,

    -- ---- Mã học sinh ----
    -- VARCHAR(20): Chuỗi ký tự tối đa 20 ký tự, không Unicode
    -- NOT NULL: Bắt buộc phải có giá trị
    StudentID     VARCHAR(20)   NOT NULL,

    -- ---- Mã môn học (chuẩn quốc tế dùng Subject Code ngắn) ----
    SubjectCode   VARCHAR(20)   NOT NULL,

    -- ---- Học kỳ: 'Fall', 'Spring', 'Summer' ----
    Semester      VARCHAR(10)   NOT NULL
                  CONSTRAINT CK_Grade_Semester 
                  CHECK (Semester IN ('Fall', 'Spring', 'Summer')),
                  -- CONSTRAINT CHECK: Chỉ chấp nhận 3 giá trị hợp lệ

    -- ---- Năm học theo chuẩn quốc tế (VD: 2025-2026) ----
    AcademicYear  VARCHAR(20)   NOT NULL,

    -- ---- Điểm số hệ 100 ----
    -- DECIMAL(5,2): Tối đa 5 chữ số, trong đó 2 chữ số sau dấu phẩy
    --              (VD: 98.75, 100.00, 0.00)
    Score         DECIMAL(5,2)  NOT NULL
                  CONSTRAINT CK_Grade_Score
                  CHECK (Score >= 0.00 AND Score <= 100.00),
                  -- CONSTRAINT: Điểm phải nằm trong khoảng 0 đến 100

    -- ---- Điểm chữ theo chuẩn quốc tế (A, A-, B+, B, B-, C+...) ----
    -- NULL: Cho phép để trống (hệ thống có thể tự tính sau)
    LetterGrade   VARCHAR(5)    NULL,

    -- ---- Hệ điểm GPA theo chuẩn Mỹ (4.0 scale) ----
    GPA           DECIMAL(3,2)  NULL
                  CONSTRAINT CK_Grade_GPA
                  CHECK (GPA IS NULL OR (GPA >= 0.00 AND GPA <= 4.00)),

    -- ---- Nhận xét của giáo viên ----
    -- NVARCHAR: Hỗ trợ Unicode (tiếng Việt, tiếng Nhật, tiếng Hàn...)
    -- 500: Tối đa 500 ký tự
    TeacherRemarks NVARCHAR(500) NULL,

    -- ---- Audit: Thời gian tạo/cập nhật bản ghi ----
    -- GETDATE(): Hàm SQL Server lấy thời điểm hiện tại (như NOW() trong MySQL)
    CreatedAt     DATETIME      NOT NULL DEFAULT GETDATE(),
    UpdatedAt     DATETIME      NULL,

    -- ---- Khóa ngoại liên kết bảng môn học (nếu có) ----
    -- SubjectID  INT  NULL REFERENCES Subject(SubjectID)
);
GO

-- ---- Index tăng tốc truy vấn theo StudentID (hay truy vấn nhất) ----
-- Index giúp SQL Server không phải duyệt toàn bộ bảng khi tìm theo StudentID
CREATE INDEX IX_Grade_StudentID ON Grade(StudentID);
GO

-- ---- Index theo SubjectCode ----
CREATE INDEX IX_Grade_SubjectCode ON Grade(SubjectCode);
GO

-- ---- Dữ liệu mẫu để test ----
INSERT INTO Grade (StudentID, SubjectCode, Semester, AcademicYear, Score, LetterGrade, GPA, TeacherRemarks)
VALUES
    ('HS001', 'MATH101', 'Fall',   '2025-2026', 95.00, 'A',  4.0, N'Excellent performance in calculus.'),
    ('HS001', 'ENG201',  'Fall',   '2025-2026', 82.50, 'B',  3.0, N'Good essay writing skills.'),
    ('HS002', 'PHY101',  'Fall',   '2025-2026', 76.00, 'C+', 2.3, N'Needs improvement in lab reports.'),
    ('HS002', 'CHEM101', 'Spring', '2025-2026', 91.00, 'A-', 3.7, N'Strong understanding of organic chemistry.'),
    ('HS003', 'HIST101', 'Spring', '2025-2026', 88.00, 'B+', 3.3, N'Well-structured historical analysis.'),
    ('HS003', 'BIO101',  'Summer', '2025-2026', 55.00, 'D+', 1.3, N'Requires additional tutoring.');
GO

-- ---- Kiểm tra kết quả ----
SELECT * FROM Grade;
GO
