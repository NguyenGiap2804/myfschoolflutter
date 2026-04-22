USE master;
GO

IF DB_ID(N'MyFSchools') IS NULL
BEGIN
    CREATE DATABASE MyFSchools;
END
GO

USE MyFSchools;
GO
-- MyFSchools full setup script
-- Single-file setup for MyFSchools schema + sample data
-- Run this file once on SQL Server to create schema and seed sample data.

-- =====================================================================
-- BEGIN backend/database/01_auth_schema.sql
-- =====================================================================

USE MyFSchools;
GO

IF OBJECT_ID('dbo.refresh_tokens', 'U') IS NOT NULL DROP TABLE dbo.refresh_tokens;
IF OBJECT_ID('dbo.parent_student_links', 'U') IS NOT NULL DROP TABLE dbo.parent_student_links;
IF OBJECT_ID('dbo.parents', 'U') IS NOT NULL DROP TABLE dbo.parents;
IF OBJECT_ID('dbo.students', 'U') IS NOT NULL DROP TABLE dbo.students;
IF OBJECT_ID('dbo.user_roles', 'U') IS NOT NULL DROP TABLE dbo.user_roles;
IF OBJECT_ID('dbo.roles', 'U') IS NOT NULL DROP TABLE dbo.roles;
IF OBJECT_ID('dbo.users', 'U') IS NOT NULL DROP TABLE dbo.users;
GO

CREATE TABLE users (
    user_id BIGINT IDENTITY(1,1) PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    email VARCHAR(100) NULL UNIQUE,
    phone VARCHAR(20) NULL UNIQUE,
    full_name NVARCHAR(100) NOT NULL,
    avatar_url VARCHAR(255) NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE'
        CONSTRAINT CK_users_status CHECK (status IN ('ACTIVE', 'INACTIVE', 'LOCKED')),
    created_at DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    updated_at DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
);
GO

CREATE TABLE roles (
    role_id INT IDENTITY(1,1) PRIMARY KEY,
    role_code VARCHAR(20) NOT NULL UNIQUE,
    role_name NVARCHAR(50) NOT NULL
);
GO

CREATE TABLE user_roles (
    user_id BIGINT NOT NULL,
    role_id INT NOT NULL,
    PRIMARY KEY (user_id, role_id),
    CONSTRAINT FK_user_roles_user FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    CONSTRAINT FK_user_roles_role FOREIGN KEY (role_id) REFERENCES roles(role_id) ON DELETE CASCADE
);
GO

CREATE TABLE students (
    student_id BIGINT IDENTITY(1,1) PRIMARY KEY,
    user_id BIGINT NOT NULL UNIQUE,
    student_code VARCHAR(20) NOT NULL UNIQUE,
    date_of_birth DATE NULL,
    gender VARCHAR(10) NULL,
    address NVARCHAR(255) NULL,
    enrollment_status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',
    created_at DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    updated_at DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    CONSTRAINT FK_students_user FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);
GO

CREATE TABLE parents (
    parent_id BIGINT IDENTITY(1,1) PRIMARY KEY,
    user_id BIGINT NOT NULL UNIQUE,
    relationship_label NVARCHAR(50) NULL,
    address NVARCHAR(255) NULL,
    created_at DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    updated_at DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    CONSTRAINT FK_parents_user FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);
GO

CREATE TABLE parent_student_links (
    link_id BIGINT IDENTITY(1,1) PRIMARY KEY,
    parent_id BIGINT NOT NULL,
    student_id BIGINT NOT NULL,
    relationship_type VARCHAR(20) NOT NULL
        CONSTRAINT CK_parent_student_links_relationship CHECK (relationship_type IN ('FATHER', 'MOTHER', 'GUARDIAN', 'OTHER')),
    is_primary BIT NOT NULL DEFAULT 0,
    created_at DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    CONSTRAINT UQ_parent_student_links UNIQUE (parent_id, student_id),
    CONSTRAINT FK_parent_student_links_parent FOREIGN KEY (parent_id) REFERENCES parents(parent_id) ON DELETE CASCADE,
    CONSTRAINT FK_parent_student_links_student FOREIGN KEY (student_id) REFERENCES students(student_id)
);
GO

CREATE TABLE refresh_tokens (
    token_id VARCHAR(36) PRIMARY KEY,
    user_id BIGINT NOT NULL,
    token_hash VARCHAR(64) NOT NULL,
    expires_at DATETIME2 NOT NULL,
    revoked_at DATETIME2 NULL,
    created_at DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    CONSTRAINT FK_refresh_tokens_user FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);
GO

CREATE INDEX IX_refresh_tokens_user ON refresh_tokens(user_id);
CREATE INDEX IX_parent_student_links_student ON parent_student_links(student_id);
GO

-- END backend/database/01_auth_schema.sql

-- =====================================================================
-- BEGIN backend/database/02_auth_seed.sql
-- =====================================================================

USE MyFSchools;
GO

INSERT INTO roles (role_code, role_name) VALUES
    ('ADMIN', N'Quản trị viên'),
    ('STUDENT', N'Học sinh'),
    ('PARENT', N'Phụ huynh');
GO

DECLARE @PasswordHash VARCHAR(255) = '$2a$11$WKXrqWDU1YdMcAe.GbZcTe2bgR1QDF851iKqYaTqVj6o5vxbRxldm';

INSERT INTO users (username, password_hash, email, phone, full_name, status) VALUES
    ('admin01', @PasswordHash, 'admin01@myfschools.local', '0900000001', N'Nguyễn Quản Trị', 'ACTIVE'),
    ('adminstudent01', @PasswordHash, 'adminstudent01@myfschools.local', '0900000002', N'Phạm Song Vai Trò', 'ACTIVE'),
    ('student01', @PasswordHash, 'student01@myfschools.local', '0900000011', N'Trần Minh Anh', 'ACTIVE'),
    ('student02', @PasswordHash, 'student02@myfschools.local', '0900000012', N'Lê Hải Đăng', 'ACTIVE'),
    ('student03', @PasswordHash, 'student03@myfschools.local', '0900000013', N'Nguyễn Bảo Ngọc', 'ACTIVE'),
    ('student04', @PasswordHash, 'student04@myfschools.local', '0900000014', N'Võ Quốc Khánh', 'ACTIVE'),
    ('student05', @PasswordHash, 'student05@myfschools.local', '0900000015', N'Phan Gia Hân', 'ACTIVE'),
    ('hybrid01', @PasswordHash, 'hybrid01@myfschools.local', '0900000016', N'Vũ Đa Vai Trò', 'ACTIVE'),
    ('parent01', @PasswordHash, 'parent01@myfschools.local', '0900000021', N'Phạm Thị Lan', 'ACTIVE'),
    ('parent02', @PasswordHash, 'parent02@myfschools.local', '0900000022', N'Lê Văn Quân', 'ACTIVE'),
    ('parent03', @PasswordHash, 'parent03@myfschools.local', '0900000023', N'Ngô Mỹ Duyên', 'ACTIVE');
GO

INSERT INTO user_roles (user_id, role_id)
SELECT u.user_id, r.role_id
FROM users u
JOIN roles r ON
    (u.username = 'admin01' AND r.role_code = 'ADMIN')
 OR (u.username = 'adminstudent01' AND r.role_code IN ('ADMIN', 'STUDENT'))
 OR (u.username IN ('student01', 'student02', 'student03', 'student04', 'student05') AND r.role_code = 'STUDENT')
 OR (u.username IN ('parent01', 'parent02', 'parent03') AND r.role_code = 'PARENT')
 OR (u.username = 'hybrid01' AND r.role_code IN ('STUDENT', 'PARENT'));
GO

INSERT INTO students (user_id, student_code, date_of_birth, gender, address, enrollment_status)
SELECT u.user_id,
       CASE u.username
           WHEN 'student01' THEN 'HS0001'
           WHEN 'student02' THEN 'HS0002'
           WHEN 'student03' THEN 'HS0003'
           WHEN 'student04' THEN 'HS0004'
           WHEN 'student05' THEN 'HS0005'
           WHEN 'hybrid01' THEN 'HS0006'
           WHEN 'adminstudent01' THEN 'HS0007'
       END,
       CASE u.username
           WHEN 'student01' THEN '2008-03-14'
           WHEN 'student02' THEN '2008-05-09'
           WHEN 'student03' THEN '2008-09-21'
           WHEN 'student04' THEN '2008-01-19'
           WHEN 'student05' THEN '2008-11-02'
           WHEN 'hybrid01' THEN '2008-07-17'
           WHEN 'adminstudent01' THEN '2008-12-05'
       END,
       CASE
           WHEN u.username IN ('student01', 'student03', 'student05') THEN 'FEMALE'
           ELSE 'MALE'
       END,
       CASE u.username
           WHEN 'student01' THEN N'Thủ Đức, TP. Hồ Chí Minh'
           WHEN 'student02' THEN N'Quận 7, TP. Hồ Chí Minh'
           WHEN 'student03' THEN N'Bình Thạnh, TP. Hồ Chí Minh'
           WHEN 'student04' THEN N'Quận 3, TP. Hồ Chí Minh'
           WHEN 'student05' THEN N'Gò Vấp, TP. Hồ Chí Minh'
           WHEN 'hybrid01' THEN N'Tân Bình, TP. Hồ Chí Minh'
           WHEN 'adminstudent01' THEN N'Quận 10, TP. Hồ Chí Minh'
       END,
       'ACTIVE'
FROM users u
WHERE u.username IN ('student01', 'student02', 'student03', 'student04', 'student05', 'hybrid01', 'adminstudent01');
GO

INSERT INTO parents (user_id, relationship_label, address)
SELECT u.user_id,
       CASE u.username
           WHEN 'parent01' THEN N'Mẹ'
           WHEN 'parent02' THEN N'Bố'
           WHEN 'parent03' THEN N'Người giám hộ'
           WHEN 'hybrid01' THEN N'Chị gái'
       END,
       CASE u.username
           WHEN 'parent01' THEN N'Thủ Đức, TP. Hồ Chí Minh'
           WHEN 'parent02' THEN N'Bình Thạnh, TP. Hồ Chí Minh'
           WHEN 'parent03' THEN N'Gò Vấp, TP. Hồ Chí Minh'
           WHEN 'hybrid01' THEN N'Tân Bình, TP. Hồ Chí Minh'
       END
FROM users u
WHERE u.username IN ('parent01', 'parent02', 'parent03', 'hybrid01');
GO

INSERT INTO parent_student_links (parent_id, student_id, relationship_type, is_primary)
SELECT p.parent_id, s.student_id, 'MOTHER', 1
FROM parents p
JOIN users pu ON pu.user_id = p.user_id AND pu.username = 'parent01'
JOIN students s ON s.student_code = 'HS0001'
UNION ALL
SELECT p.parent_id, s.student_id, 'MOTHER', 0
FROM parents p
JOIN users pu ON pu.user_id = p.user_id AND pu.username = 'parent01'
JOIN students s ON s.student_code = 'HS0002'
UNION ALL
SELECT p.parent_id, s.student_id, 'FATHER', 1
FROM parents p
JOIN users pu ON pu.user_id = p.user_id AND pu.username = 'parent02'
JOIN students s ON s.student_code = 'HS0003'
UNION ALL
SELECT p.parent_id, s.student_id, 'GUARDIAN', 1
FROM parents p
JOIN users pu ON pu.user_id = p.user_id AND pu.username = 'parent03'
JOIN students s ON s.student_code = 'HS0004'
UNION ALL
SELECT p.parent_id, s.student_id, 'GUARDIAN', 0
FROM parents p
JOIN users pu ON pu.user_id = p.user_id AND pu.username = 'parent03'
JOIN students s ON s.student_code = 'HS0005'
UNION ALL
SELECT p.parent_id, s.student_id, 'OTHER', 1
FROM parents p
JOIN users pu ON pu.user_id = p.user_id AND pu.username = 'hybrid01'
JOIN students s ON s.student_code = 'HS0006';
GO

-- END backend/database/02_auth_seed.sql

-- =====================================================================
-- BEGIN backend/database/03_student_schema.sql
-- =====================================================================

USE MyFSchools;
GO

IF OBJECT_ID('dbo.request_updates', 'U') IS NOT NULL DROP TABLE dbo.request_updates;
IF OBJECT_ID('dbo.requests', 'U') IS NOT NULL DROP TABLE dbo.requests;
IF OBJECT_ID('dbo.notification_reads', 'U') IS NOT NULL DROP TABLE dbo.notification_reads;
IF OBJECT_ID('dbo.notifications', 'U') IS NOT NULL DROP TABLE dbo.notifications;
IF OBJECT_ID('dbo.attendance_records', 'U') IS NOT NULL DROP TABLE dbo.attendance_records;
IF OBJECT_ID('dbo.attendance_sessions', 'U') IS NOT NULL DROP TABLE dbo.attendance_sessions;
IF OBJECT_ID('dbo.grade_records', 'U') IS NOT NULL DROP TABLE dbo.grade_records;
IF OBJECT_ID('dbo.grade_categories', 'U') IS NOT NULL DROP TABLE dbo.grade_categories;
IF OBJECT_ID('dbo.grade_summaries', 'U') IS NOT NULL DROP TABLE dbo.grade_summaries;
IF OBJECT_ID('dbo.exam_schedules', 'U') IS NOT NULL DROP TABLE dbo.exam_schedules;
IF OBJECT_ID('dbo.class_schedules', 'U') IS NOT NULL DROP TABLE dbo.class_schedules;
IF OBJECT_ID('dbo.class_students', 'U') IS NOT NULL DROP TABLE dbo.class_students;
IF OBJECT_ID('dbo.classes', 'U') IS NOT NULL DROP TABLE dbo.classes;
IF OBJECT_ID('dbo.subjects', 'U') IS NOT NULL DROP TABLE dbo.subjects;
IF OBJECT_ID('dbo.academic_terms', 'U') IS NOT NULL DROP TABLE dbo.academic_terms;
GO

CREATE TABLE academic_terms (
    term_id BIGINT IDENTITY(1,1) PRIMARY KEY,
    term_code VARCHAR(30) NOT NULL UNIQUE,
    term_name NVARCHAR(100) NOT NULL,
    school_year VARCHAR(20) NOT NULL,
    semester_no INT NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE'
        CONSTRAINT CK_academic_terms_status CHECK (status IN ('PLANNED', 'ACTIVE', 'CLOSED'))
);
GO

CREATE TABLE subjects (
    subject_id BIGINT IDENTITY(1,1) PRIMARY KEY,
    subject_code VARCHAR(20) NOT NULL UNIQUE,
    subject_name NVARCHAR(200) NOT NULL,
    credits INT NOT NULL DEFAULT 3,
    status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE'
        CONSTRAINT CK_subjects_status CHECK (status IN ('ACTIVE', 'INACTIVE'))
);
GO

CREATE TABLE classes (
    class_id BIGINT IDENTITY(1,1) PRIMARY KEY,
    class_code VARCHAR(30) NOT NULL UNIQUE,
    subject_id BIGINT NOT NULL,
    term_id BIGINT NOT NULL,
    room_default VARCHAR(30) NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE'
        CONSTRAINT CK_classes_status CHECK (status IN ('ACTIVE', 'INACTIVE')),
    CONSTRAINT FK_classes_subject FOREIGN KEY (subject_id) REFERENCES subjects(subject_id),
    CONSTRAINT FK_classes_term FOREIGN KEY (term_id) REFERENCES academic_terms(term_id)
);
GO

CREATE TABLE class_students (
    class_id BIGINT NOT NULL,
    student_id BIGINT NOT NULL,
    PRIMARY KEY (class_id, student_id),
    CONSTRAINT FK_class_students_class FOREIGN KEY (class_id) REFERENCES classes(class_id) ON DELETE CASCADE,
    CONSTRAINT FK_class_students_student FOREIGN KEY (student_id) REFERENCES students(student_id) ON DELETE CASCADE
);
GO

CREATE TABLE class_schedules (
    schedule_id BIGINT IDENTITY(1,1) PRIMARY KEY,
    class_id BIGINT NOT NULL,
    day_of_week INT NOT NULL CONSTRAINT CK_class_schedules_day CHECK (day_of_week BETWEEN 2 AND 7),
    slot_no INT NOT NULL CONSTRAINT CK_class_schedules_slot CHECK (slot_no BETWEEN 1 AND 6),
    start_time TIME NOT NULL,
    end_time TIME NOT NULL,
    room VARCHAR(30) NOT NULL,
    effective_from DATE NOT NULL,
    effective_to DATE NULL,
    CONSTRAINT FK_class_schedules_class FOREIGN KEY (class_id) REFERENCES classes(class_id) ON DELETE CASCADE
);
GO

CREATE TABLE exam_schedules (
    exam_id BIGINT IDENTITY(1,1) PRIMARY KEY,
    class_id BIGINT NOT NULL,
    exam_type VARCHAR(20) NOT NULL
        CONSTRAINT CK_exam_schedules_type CHECK (exam_type IN ('QUIZ', 'MIDTERM', 'FINAL', 'PRACTICAL')),
    exam_date DATE NOT NULL,
    start_time TIME NOT NULL,
    end_time TIME NOT NULL,
    room VARCHAR(30) NOT NULL,
    note NVARCHAR(255) NULL,
    CONSTRAINT FK_exam_schedules_class FOREIGN KEY (class_id) REFERENCES classes(class_id) ON DELETE CASCADE
);
GO

CREATE TABLE grade_categories (
    category_id BIGINT IDENTITY(1,1) PRIMARY KEY,
    class_id BIGINT NOT NULL,
    category_name NVARCHAR(100) NOT NULL,
    weight_percent DECIMAL(5,2) NOT NULL,
    display_order INT NOT NULL,
    CONSTRAINT FK_grade_categories_class FOREIGN KEY (class_id) REFERENCES classes(class_id) ON DELETE CASCADE
);
GO

CREATE TABLE grade_records (
    grade_id BIGINT IDENTITY(1,1) PRIMARY KEY,
    class_id BIGINT NOT NULL,
    student_id BIGINT NOT NULL,
    category_id BIGINT NOT NULL,
    score DECIMAL(5,2) NOT NULL CONSTRAINT CK_grade_records_score CHECK (score BETWEEN 0 AND 100),
    note NVARCHAR(255) NULL,
    graded_at DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    CONSTRAINT FK_grade_records_class FOREIGN KEY (class_id) REFERENCES classes(class_id) ON DELETE CASCADE,
    CONSTRAINT FK_grade_records_student FOREIGN KEY (student_id) REFERENCES students(student_id) ON DELETE CASCADE,
    CONSTRAINT FK_grade_records_category FOREIGN KEY (category_id) REFERENCES grade_categories(category_id)
);
GO

CREATE TABLE grade_summaries (
    summary_id BIGINT IDENTITY(1,1) PRIMARY KEY,
    class_id BIGINT NOT NULL,
    student_id BIGINT NOT NULL,
    average_score DECIMAL(5,2) NOT NULL,
    letter_grade VARCHAR(5) NOT NULL,
    gpa_value DECIMAL(3,2) NOT NULL,
    teacher_remark NVARCHAR(255) NULL,
    CONSTRAINT UQ_grade_summaries UNIQUE (class_id, student_id),
    CONSTRAINT FK_grade_summaries_class FOREIGN KEY (class_id) REFERENCES classes(class_id) ON DELETE CASCADE,
    CONSTRAINT FK_grade_summaries_student FOREIGN KEY (student_id) REFERENCES students(student_id) ON DELETE CASCADE
);
GO

CREATE TABLE attendance_sessions (
    session_id BIGINT IDENTITY(1,1) PRIMARY KEY,
    class_id BIGINT NOT NULL,
    session_date DATE NOT NULL,
    slot_no INT NOT NULL,
    room VARCHAR(30) NOT NULL,
    CONSTRAINT UQ_attendance_sessions UNIQUE (class_id, session_date, slot_no),
    CONSTRAINT FK_attendance_sessions_class FOREIGN KEY (class_id) REFERENCES classes(class_id) ON DELETE CASCADE
);
GO

CREATE TABLE attendance_records (
    attendance_id BIGINT IDENTITY(1,1) PRIMARY KEY,
    session_id BIGINT NOT NULL,
    student_id BIGINT NOT NULL,
    status VARCHAR(20) NOT NULL
        CONSTRAINT CK_attendance_records_status CHECK (status IN ('PRESENT', 'ABSENT', 'LATE', 'EXCUSED')),
    note NVARCHAR(255) NULL,
    CONSTRAINT UQ_attendance_records UNIQUE (session_id, student_id),
    CONSTRAINT FK_attendance_records_session FOREIGN KEY (session_id) REFERENCES attendance_sessions(session_id) ON DELETE CASCADE,
    CONSTRAINT FK_attendance_records_student FOREIGN KEY (student_id) REFERENCES students(student_id) ON DELETE CASCADE
);
GO

CREATE TABLE notifications (
    notification_id BIGINT IDENTITY(1,1) PRIMARY KEY,
    title NVARCHAR(200) NOT NULL,
    content NVARCHAR(MAX) NOT NULL,
    audience_type VARCHAR(30) NOT NULL
        CONSTRAINT CK_notifications_audience CHECK (audience_type IN ('ALL', 'STUDENT', 'PARENT', 'PARENT_OF_STUDENT')),
    target_student_id BIGINT NULL,
    created_by_user_id BIGINT NOT NULL,
    published_at DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    status VARCHAR(20) NOT NULL DEFAULT 'PUBLISHED'
        CONSTRAINT CK_notifications_status CHECK (status IN ('DRAFT', 'PUBLISHED', 'ARCHIVED')),
    CONSTRAINT FK_notifications_target_student FOREIGN KEY (target_student_id) REFERENCES students(student_id),
    CONSTRAINT FK_notifications_created_by FOREIGN KEY (created_by_user_id) REFERENCES users(user_id)
);
GO

CREATE TABLE notification_reads (
    notification_id BIGINT NOT NULL,
    user_id BIGINT NOT NULL,
    read_at DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    PRIMARY KEY (notification_id, user_id),
    CONSTRAINT FK_notification_reads_notification FOREIGN KEY (notification_id) REFERENCES notifications(notification_id) ON DELETE CASCADE,
    CONSTRAINT FK_notification_reads_user FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);
GO

CREATE TABLE requests (
    request_id BIGINT IDENTITY(1,1) PRIMARY KEY,
    created_by_user_id BIGINT NOT NULL,
    student_id BIGINT NOT NULL,
    request_type VARCHAR(20) NOT NULL
        CONSTRAINT CK_requests_type CHECK (request_type IN ('LEAVE', 'EXAM_DELAY', 'GRADE_REVIEW', 'OTHER')),
    title NVARCHAR(200) NOT NULL,
    content NVARCHAR(MAX) NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'PENDING'
        CONSTRAINT CK_requests_status CHECK (status IN ('PENDING', 'IN_PROGRESS', 'APPROVED', 'REJECTED')),
    submitted_at DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    last_updated_at DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    CONSTRAINT FK_requests_created_by FOREIGN KEY (created_by_user_id) REFERENCES users(user_id),
    CONSTRAINT FK_requests_student FOREIGN KEY (student_id) REFERENCES students(student_id)
);
GO

CREATE TABLE request_updates (
    update_id BIGINT IDENTITY(1,1) PRIMARY KEY,
    request_id BIGINT NOT NULL,
    updated_by_user_id BIGINT NOT NULL,
    old_status VARCHAR(20) NULL,
    new_status VARCHAR(20) NOT NULL,
    comment NVARCHAR(255) NULL,
    updated_at DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    CONSTRAINT FK_request_updates_request FOREIGN KEY (request_id) REFERENCES requests(request_id) ON DELETE CASCADE,
    CONSTRAINT FK_request_updates_user FOREIGN KEY (updated_by_user_id) REFERENCES users(user_id)
);
GO

CREATE INDEX IX_class_students_student ON class_students(student_id);
CREATE INDEX IX_grade_summaries_student ON grade_summaries(student_id);
CREATE INDEX IX_attendance_records_student ON attendance_records(student_id);
CREATE INDEX IX_notifications_target_student ON notifications(target_student_id);
CREATE INDEX IX_requests_student_status ON requests(student_id, status);
GO

-- END backend/database/03_student_schema.sql

-- =====================================================================
-- BEGIN backend/database/04_student_seed.sql
-- =====================================================================

USE MyFSchools;
GO

INSERT INTO academic_terms (term_code, term_name, school_year, semester_no, start_date, end_date, status) VALUES
    ('2025-FALL', N'Học kỳ Thu 2025', '2025-2026', 1, '2025-09-05', '2025-12-20', 'CLOSED'),
    ('2026-SPRING', N'Học kỳ Xuân 2026', '2025-2026', 2, '2026-01-05', '2026-05-30', 'ACTIVE'),
    ('2026-SUMMER', N'Học kỳ Hè 2026', '2025-2026', 3, '2026-06-15', '2026-08-20', 'PLANNED');
GO

INSERT INTO subjects (subject_code, subject_name, credits, status) VALUES
    ('PRM393', N'Lập trình di động', 3, 'ACTIVE'),
    ('SWP391', N'Dự án phát triển ứng dụng', 3, 'ACTIVE'),
    ('DBI202', N'Cơ sở dữ liệu', 3, 'ACTIVE'),
    ('MAS291', N'Xác suất thống kê', 3, 'ACTIVE'),
    ('WED201', N'Thiết kế web', 3, 'ACTIVE'),
    ('OSG202', N'Hệ điều hành', 3, 'ACTIVE');
GO

INSERT INTO classes (class_code, subject_id, term_id, room_default, status)
SELECT 'PRM393-SP26-A', s.subject_id, t.term_id, 'DE-212', 'ACTIVE'
FROM subjects s CROSS JOIN academic_terms t
WHERE s.subject_code = 'PRM393' AND t.term_code = '2026-SPRING'
UNION ALL
SELECT 'SWP391-SP26-A', s.subject_id, t.term_id, 'DE-305', 'ACTIVE'
FROM subjects s CROSS JOIN academic_terms t
WHERE s.subject_code = 'SWP391' AND t.term_code = '2026-SPRING'
UNION ALL
SELECT 'DBI202-SP26-A', s.subject_id, t.term_id, 'BE-108', 'ACTIVE'
FROM subjects s CROSS JOIN academic_terms t
WHERE s.subject_code = 'DBI202' AND t.term_code = '2026-SPRING'
UNION ALL
SELECT 'MAS291-SP26-A', s.subject_id, t.term_id, 'AL-205', 'ACTIVE'
FROM subjects s CROSS JOIN academic_terms t
WHERE s.subject_code = 'MAS291' AND t.term_code = '2026-SPRING'
UNION ALL
SELECT 'WED201-SP26-A', s.subject_id, t.term_id, 'LAB-103', 'ACTIVE'
FROM subjects s CROSS JOIN academic_terms t
WHERE s.subject_code = 'WED201' AND t.term_code = '2026-SPRING'
UNION ALL
SELECT 'OSG202-SP26-A', s.subject_id, t.term_id, 'BE-204', 'ACTIVE'
FROM subjects s CROSS JOIN academic_terms t
WHERE s.subject_code = 'OSG202' AND t.term_code = '2026-SPRING';
GO

INSERT INTO class_students (class_id, student_id)
SELECT c.class_id, s.student_id
FROM classes c
JOIN students s ON s.student_code IN ('HS0001', 'HS0002', 'HS0003', 'HS0004', 'HS0005', 'HS0006', 'HS0007')
WHERE c.class_code IN ('PRM393-SP26-A', 'SWP391-SP26-A', 'MAS291-SP26-A');

INSERT INTO class_students (class_id, student_id)
SELECT c.class_id, s.student_id
FROM classes c
JOIN students s ON s.student_code IN ('HS0001', 'HS0002', 'HS0003', 'HS0006', 'HS0007')
WHERE c.class_code IN ('DBI202-SP26-A', 'WED201-SP26-A');

INSERT INTO class_students (class_id, student_id)
SELECT c.class_id, s.student_id
FROM classes c
JOIN students s ON s.student_code IN ('HS0002', 'HS0003', 'HS0004', 'HS0005')
WHERE c.class_code = 'OSG202-SP26-A';
GO

INSERT INTO class_schedules (class_id, day_of_week, slot_no, start_time, end_time, room, effective_from, effective_to)
SELECT class_id, 2, 1, '07:30', '09:00', 'DE-212', '2026-01-05', NULL FROM classes WHERE class_code = 'PRM393-SP26-A'
UNION ALL
SELECT class_id, 4, 3, '13:00', '14:30', 'LAB-201', '2026-01-05', NULL FROM classes WHERE class_code = 'PRM393-SP26-A'
UNION ALL
SELECT class_id, 3, 2, '09:30', '11:00', 'DE-305', '2026-01-05', NULL FROM classes WHERE class_code = 'SWP391-SP26-A'
UNION ALL
SELECT class_id, 5, 1, '07:30', '09:00', 'DE-305', '2026-01-05', NULL FROM classes WHERE class_code = 'SWP391-SP26-A'
UNION ALL
SELECT class_id, 6, 2, '09:30', '11:00', 'BE-108', '2026-01-05', NULL FROM classes WHERE class_code = 'DBI202-SP26-A'
UNION ALL
SELECT class_id, 3, 4, '14:45', '16:15', 'AL-205', '2026-01-05', NULL FROM classes WHERE class_code = 'MAS291-SP26-A'
UNION ALL
SELECT class_id, 5, 3, '13:00', '14:30', 'LAB-103', '2026-01-05', NULL FROM classes WHERE class_code = 'WED201-SP26-A'
UNION ALL
SELECT class_id, 2, 4, '14:45', '16:15', 'BE-204', '2026-01-05', NULL FROM classes WHERE class_code = 'OSG202-SP26-A';
GO

INSERT INTO exam_schedules (class_id, exam_type, exam_date, start_time, end_time, room, note)
SELECT class_id, 'MIDTERM', '2026-04-20', '09:00', '10:30', 'HALL-A', N'Giữa kỳ'
FROM classes WHERE class_code = 'PRM393-SP26-A'
UNION ALL
SELECT class_id, 'FINAL', '2026-05-22', '13:00', '15:00', 'HALL-B', N'Thi cuối kỳ'
FROM classes WHERE class_code = 'SWP391-SP26-A'
UNION ALL
SELECT class_id, 'FINAL', '2026-05-25', '09:00', '10:30', 'HALL-C', N'Thi cuối kỳ'
FROM classes WHERE class_code = 'DBI202-SP26-A'
UNION ALL
SELECT class_id, 'MIDTERM', '2026-04-23', '13:30', '15:00', 'HALL-D', N'Giữa kỳ'
FROM classes WHERE class_code = 'MAS291-SP26-A'
UNION ALL
SELECT class_id, 'PRACTICAL', '2026-05-17', '07:30', '10:00', 'LAB-105', N'Thực hành cuối kỳ'
FROM classes WHERE class_code = 'WED201-SP26-A'
UNION ALL
SELECT class_id, 'FINAL', '2026-05-28', '15:30', '17:00', 'HALL-E', N'Thi cuối kỳ'
FROM classes WHERE class_code = 'OSG202-SP26-A';
GO

INSERT INTO grade_categories (class_id, category_name, weight_percent, display_order)
SELECT class_id, N'Assignment', 20, 1 FROM classes WHERE class_code = 'PRM393-SP26-A'
UNION ALL
SELECT class_id, N'Midterm', 30, 2 FROM classes WHERE class_code = 'PRM393-SP26-A'
UNION ALL
SELECT class_id, N'Final', 50, 3 FROM classes WHERE class_code = 'PRM393-SP26-A'
UNION ALL
SELECT class_id, N'Project', 40, 1 FROM classes WHERE class_code = 'SWP391-SP26-A'
UNION ALL
SELECT class_id, N'Final', 60, 2 FROM classes WHERE class_code = 'SWP391-SP26-A'
UNION ALL
SELECT class_id, N'Quiz', 20, 1 FROM classes WHERE class_code = 'DBI202-SP26-A'
UNION ALL
SELECT class_id, N'Midterm', 30, 2 FROM classes WHERE class_code = 'DBI202-SP26-A'
UNION ALL
SELECT class_id, N'Final', 50, 3 FROM classes WHERE class_code = 'DBI202-SP26-A'
UNION ALL
SELECT class_id, N'Quiz', 25, 1 FROM classes WHERE class_code = 'MAS291-SP26-A'
UNION ALL
SELECT class_id, N'Midterm', 25, 2 FROM classes WHERE class_code = 'MAS291-SP26-A'
UNION ALL
SELECT class_id, N'Final', 50, 3 FROM classes WHERE class_code = 'MAS291-SP26-A'
UNION ALL
SELECT class_id, N'Lab', 40, 1 FROM classes WHERE class_code = 'WED201-SP26-A'
UNION ALL
SELECT class_id, N'Final', 60, 2 FROM classes WHERE class_code = 'WED201-SP26-A'
UNION ALL
SELECT class_id, N'Quiz', 20, 1 FROM classes WHERE class_code = 'OSG202-SP26-A'
UNION ALL
SELECT class_id, N'Midterm', 30, 2 FROM classes WHERE class_code = 'OSG202-SP26-A'
UNION ALL
SELECT class_id, N'Final', 50, 3 FROM classes WHERE class_code = 'OSG202-SP26-A';
GO

INSERT INTO grade_records (class_id, student_id, category_id, score, note)
SELECT gc.class_id, cs.student_id, gc.category_id,
       CASE st.student_code
           WHEN 'HS0001' THEN 92
           WHEN 'HS0002' THEN 81
           WHEN 'HS0003' THEN 88
           WHEN 'HS0004' THEN 76
           WHEN 'HS0005' THEN 84
           WHEN 'HS0006' THEN 89
           ELSE 91
       END - ((gc.display_order - 1) * 2),
       N'Điểm seed'
FROM grade_categories gc
JOIN class_students cs ON cs.class_id = gc.class_id
JOIN students st ON st.student_id = cs.student_id
WHERE gc.class_id IN (SELECT class_id FROM classes WHERE class_code IN ('PRM393-SP26-A', 'SWP391-SP26-A', 'MAS291-SP26-A'));

INSERT INTO grade_records (class_id, student_id, category_id, score, note)
SELECT gc.class_id, cs.student_id, gc.category_id,
       CASE st.student_code
           WHEN 'HS0001' THEN 85
           WHEN 'HS0002' THEN 78
           WHEN 'HS0003' THEN 90
           WHEN 'HS0006' THEN 87
           ELSE 82
       END - ((gc.display_order - 1) * 3),
       N'Điểm seed'
FROM grade_categories gc
JOIN class_students cs ON cs.class_id = gc.class_id
JOIN students st ON st.student_id = cs.student_id
WHERE gc.class_id IN (SELECT class_id FROM classes WHERE class_code IN ('DBI202-SP26-A', 'WED201-SP26-A'));

INSERT INTO grade_records (class_id, student_id, category_id, score, note)
SELECT gc.class_id, cs.student_id, gc.category_id,
       CASE st.student_code
           WHEN 'HS0002' THEN 74
           WHEN 'HS0003' THEN 83
           WHEN 'HS0004' THEN 71
           WHEN 'HS0005' THEN 80
       END - ((gc.display_order - 1) * 2),
       N'Điểm seed'
FROM grade_categories gc
JOIN class_students cs ON cs.class_id = gc.class_id
JOIN students st ON st.student_id = cs.student_id
WHERE gc.class_id = (SELECT class_id FROM classes WHERE class_code = 'OSG202-SP26-A');
GO

INSERT INTO grade_summaries (class_id, student_id, average_score, letter_grade, gpa_value, teacher_remark)
SELECT c.class_id, s.student_id,
       AVG(CAST(gr.score AS FLOAT)) AS average_score,
       CASE
           WHEN AVG(CAST(gr.score AS FLOAT)) >= 90 THEN 'A'
           WHEN AVG(CAST(gr.score AS FLOAT)) >= 85 THEN 'A-'
           WHEN AVG(CAST(gr.score AS FLOAT)) >= 80 THEN 'B+'
           WHEN AVG(CAST(gr.score AS FLOAT)) >= 75 THEN 'B'
           ELSE 'C'
       END,
       CASE
           WHEN AVG(CAST(gr.score AS FLOAT)) >= 90 THEN 4.0
           WHEN AVG(CAST(gr.score AS FLOAT)) >= 85 THEN 3.7
           WHEN AVG(CAST(gr.score AS FLOAT)) >= 80 THEN 3.3
           WHEN AVG(CAST(gr.score AS FLOAT)) >= 75 THEN 3.0
           ELSE 2.5
       END,
       CASE
           WHEN AVG(CAST(gr.score AS FLOAT)) >= 85 THEN N'Kết quả tốt'
           WHEN AVG(CAST(gr.score AS FLOAT)) >= 75 THEN N'Cần giữ nhịp học tập ổn định'
           ELSE N'Cần cải thiện thêm'
       END
FROM classes c
JOIN grade_records gr ON gr.class_id = c.class_id
JOIN students s ON s.student_id = gr.student_id
GROUP BY c.class_id, s.student_id;
GO

INSERT INTO attendance_sessions (class_id, session_date, slot_no, room)
SELECT class_id, '2026-04-07', 1, 'DE-212' FROM classes WHERE class_code = 'PRM393-SP26-A'
UNION ALL
SELECT class_id, '2026-04-09', 3, 'LAB-201' FROM classes WHERE class_code = 'PRM393-SP26-A'
UNION ALL
SELECT class_id, '2026-04-08', 2, 'DE-305' FROM classes WHERE class_code = 'SWP391-SP26-A'
UNION ALL
SELECT class_id, '2026-04-11', 2, 'BE-108' FROM classes WHERE class_code = 'DBI202-SP26-A'
UNION ALL
SELECT class_id, '2026-04-10', 4, 'AL-205' FROM classes WHERE class_code = 'MAS291-SP26-A'
UNION ALL
SELECT class_id, '2026-04-12', 3, 'LAB-103' FROM classes WHERE class_code = 'WED201-SP26-A'
UNION ALL
SELECT class_id, '2026-04-14', 4, 'BE-204' FROM classes WHERE class_code = 'OSG202-SP26-A';
GO

INSERT INTO attendance_records (session_id, student_id, status, note)
SELECT ats.session_id, cs.student_id,
       CASE
           WHEN st.student_code = 'HS0002' AND ats.session_date IN ('2026-04-07', '2026-04-14') THEN 'ABSENT'
           WHEN st.student_code = 'HS0001' AND ats.session_date = '2026-04-11' THEN 'LATE'
           WHEN st.student_code = 'HS0004' AND ats.session_date = '2026-04-10' THEN 'ABSENT'
           WHEN st.student_code = 'HS0005' AND ats.session_date = '2026-04-14' THEN 'EXCUSED'
           ELSE 'PRESENT'
       END,
       N'Dữ liệu seed'
FROM attendance_sessions ats
JOIN class_students cs ON cs.class_id = ats.class_id
JOIN students st ON st.student_id = cs.student_id;
GO

INSERT INTO notifications (title, content, audience_type, target_student_id, created_by_user_id, published_at, status)
SELECT N'Thông báo nghỉ lễ 30/04', N'Toàn trường nghỉ lễ từ 30/04 đến 01/05.', 'ALL', NULL, u.user_id, DATEADD(DAY, -7, SYSUTCDATETIME()), 'PUBLISHED'
FROM users u WHERE u.username = 'admin01'
UNION ALL
SELECT N'Cập nhật lịch thi cuối kỳ', N'Học sinh cần kiểm tra lịch thi trên cổng thông tin trong tuần này.', 'STUDENT', NULL, u.user_id, DATEADD(DAY, -3, SYSUTCDATETIME()), 'PUBLISHED'
FROM users u WHERE u.username = 'admin01'
UNION ALL
SELECT N'Nhắc nhở chuyên cần HS0002', N'Học sinh HS0002 đã có nhiều buổi vắng, vui lòng theo dõi sát.', 'STUDENT', s.student_id, u.user_id, DATEADD(DAY, -2, SYSUTCDATETIME()), 'PUBLISHED'
FROM users u JOIN students s ON s.student_code = 'HS0002' WHERE u.username = 'admin01'
UNION ALL
SELECT N'Nhắc nhở chuyên cần HS0004', N'Học sinh HS0004 cần cải thiện chuyên cần trong tháng này.', 'STUDENT', s.student_id, u.user_id, DATEADD(DAY, -1, SYSUTCDATETIME()), 'PUBLISHED'
FROM users u JOIN students s ON s.student_code = 'HS0004' WHERE u.username = 'admin01'
UNION ALL
SELECT N'Thông báo phụ huynh đầu tháng', N'Phụ huynh vui lòng kiểm tra chuyên cần, điểm số và lịch thi của con.', 'PARENT', NULL, u.user_id, DATEADD(DAY, -6, SYSUTCDATETIME()), 'PUBLISHED'
FROM users u WHERE u.username = 'admin01'
UNION ALL
SELECT N'Nhắc phụ huynh HS0001', N'Phụ huynh của HS0001 vui lòng xác nhận đơn nghỉ học gần nhất.', 'PARENT_OF_STUDENT', s.student_id, u.user_id, DATEADD(DAY, -1, SYSUTCDATETIME()), 'PUBLISHED'
FROM users u JOIN students s ON s.student_code = 'HS0001' WHERE u.username = 'admin01'
UNION ALL
SELECT N'Thông báo draft cho admin', N'Dùng để test lọc trạng thái thông báo trên web admin.', 'ALL', NULL, u.user_id, DATEADD(HOUR, -12, SYSUTCDATETIME()), 'DRAFT'
FROM users u WHERE u.username = 'admin01'
UNION ALL
SELECT N'Thông báo đã lưu trữ', N'Dùng để test trạng thái archived.', 'ALL', NULL, u.user_id, DATEADD(DAY, -15, SYSUTCDATETIME()), 'ARCHIVED'
FROM users u WHERE u.username = 'admin01';
GO

INSERT INTO notification_reads (notification_id, user_id, read_at)
SELECT n.notification_id, u.user_id, DATEADD(HOUR, -10, SYSUTCDATETIME())
FROM notifications n
JOIN users u ON u.username = 'student01'
WHERE n.title = N'Thông báo nghỉ lễ 30/04'
UNION ALL
SELECT n.notification_id, u.user_id, DATEADD(HOUR, -4, SYSUTCDATETIME())
FROM notifications n
JOIN users u ON u.username = 'student02'
WHERE n.title = N'Cập nhật lịch thi cuối kỳ';
GO

INSERT INTO requests (created_by_user_id, student_id, request_type, title, content, status, submitted_at, last_updated_at)
SELECT u.user_id, s.student_id, 'LEAVE', N'Xin nghỉ học ngày 15/04', N'Em xin phép nghỉ học vì lý do sức khỏe.', 'PENDING', DATEADD(DAY, -2, SYSUTCDATETIME()), DATEADD(DAY, -2, SYSUTCDATETIME())
FROM users u JOIN students s ON s.student_code = 'HS0001'
WHERE u.username = 'student01'
UNION ALL
SELECT u.user_id, s.student_id, 'GRADE_REVIEW', N'Xin phúc khảo DBI202', N'Em mong được xem lại điểm giữa kỳ DBI202.', 'APPROVED', DATEADD(DAY, -9, SYSUTCDATETIME()), DATEADD(DAY, -7, SYSUTCDATETIME())
FROM users u JOIN students s ON s.student_code = 'HS0002'
WHERE u.username = 'student02'
UNION ALL
SELECT u.user_id, s.student_id, 'EXAM_DELAY', N'Xin đổi ca thi WED201', N'Em bị trùng lịch thi câu lạc bộ và mong được đổi ca.', 'IN_PROGRESS', DATEADD(DAY, -4, SYSUTCDATETIME()), DATEADD(DAY, -1, SYSUTCDATETIME())
FROM users u JOIN students s ON s.student_code = 'HS0003'
WHERE u.username = 'student03'
UNION ALL
SELECT u.user_id, s.student_id, 'OTHER', N'Đề nghị cập nhật email liên hệ', N'Em muốn cập nhật email liên hệ mới trên hệ thống.', 'REJECTED', DATEADD(DAY, -8, SYSUTCDATETIME()), DATEADD(DAY, -6, SYSUTCDATETIME())
FROM users u JOIN students s ON s.student_code = 'HS0004'
WHERE u.username = 'student04'
UNION ALL
SELECT u.user_id, s.student_id, 'LEAVE', N'Xin phép nghỉ buổi thực hành', N'Em có việc gia đình đột xuất vào buổi thực hành tuần này.', 'PENDING', DATEADD(HOUR, -20, SYSUTCDATETIME()), DATEADD(HOUR, -20, SYSUTCDATETIME())
FROM users u JOIN students s ON s.student_code = 'HS0006'
WHERE u.username = 'hybrid01';
GO

INSERT INTO request_updates (request_id, updated_by_user_id, old_status, new_status, comment, updated_at)
SELECT r.request_id, u.user_id, NULL, 'PENDING', N'Học sinh đã gửi đơn.', DATEADD(DAY, -2, SYSUTCDATETIME())
FROM requests r JOIN users u ON u.username = 'student01'
WHERE r.title = N'Xin nghỉ học ngày 15/04'
UNION ALL
SELECT r.request_id, u.user_id, 'PENDING', 'APPROVED', N'Đã tiếp nhận và phê duyệt.', DATEADD(DAY, -7, SYSUTCDATETIME())
FROM requests r JOIN users u ON u.username = 'admin01'
WHERE r.title = N'Xin phúc khảo DBI202'
UNION ALL
SELECT r.request_id, u.user_id, 'PENDING', 'IN_PROGRESS', N'Đang xác minh lịch thi với phòng đào tạo.', DATEADD(DAY, -1, SYSUTCDATETIME())
FROM requests r JOIN users u ON u.username = 'admin01'
WHERE r.title = N'Xin đổi ca thi WED201'
UNION ALL
SELECT r.request_id, u.user_id, 'PENDING', 'REJECTED', N'Thông tin chưa đủ để cập nhật hồ sơ.', DATEADD(DAY, -6, SYSUTCDATETIME())
FROM requests r JOIN users u ON u.username = 'admin01'
WHERE r.title = N'Đề nghị cập nhật email liên hệ'
UNION ALL
SELECT r.request_id, u.user_id, NULL, 'PENDING', N'Đơn mới được tạo.', DATEADD(HOUR, -20, SYSUTCDATETIME())
FROM requests r JOIN users u ON u.username = 'hybrid01'
WHERE r.title = N'Xin phép nghỉ buổi thực hành';
GO

-- END backend/database/04_student_seed.sql

-- =====================================================================
-- BEGIN backend/database/05_parent_seed.sql
-- =====================================================================

USE MyFSchools;
GO

INSERT INTO notifications (title, content, audience_type, target_student_id, created_by_user_id, published_at, status)
SELECT N'Thông báo phụ huynh tháng 4', N'Phụ huynh vui lòng theo dõi chuyên cần và lịch thi cuối kỳ của học sinh.', 'PARENT', NULL, u.user_id, SYSUTCDATETIME(), 'PUBLISHED'
FROM users u
WHERE u.username = 'admin01'
UNION ALL
SELECT N'Thông báo riêng cho phụ huynh HS0003', N'HS0003 có lịch thi giữa kỳ cần chuẩn bị trong tuần tới.', 'PARENT_OF_STUDENT', s.student_id, u.user_id, DATEADD(HOUR, -6, SYSUTCDATETIME()), 'PUBLISHED'
FROM users u
JOIN students s ON s.student_code = 'HS0003'
WHERE u.username = 'admin01'
UNION ALL
SELECT N'Thông báo nhắc phụ huynh HS0005', N'Phụ huynh HS0005 vui lòng xác nhận thông tin liên hệ trước 20/04.', 'PARENT_OF_STUDENT', s.student_id, u.user_id, DATEADD(HOUR, -3, SYSUTCDATETIME()), 'PUBLISHED'
FROM users u
JOIN students s ON s.student_code = 'HS0005'
WHERE u.username = 'admin01';
GO

INSERT INTO requests (created_by_user_id, student_id, request_type, title, content, status, submitted_at, last_updated_at)
SELECT u.user_id, s.student_id, 'LEAVE', N'Xin phép cho HS0001 nghỉ học ngày 18/04', N'Phụ huynh xin phép cho học sinh nghỉ học để khám định kỳ.', 'IN_PROGRESS', DATEADD(DAY, -3, SYSUTCDATETIME()), DATEADD(DAY, -1, SYSUTCDATETIME())
FROM users u
JOIN students s ON s.student_code = 'HS0001'
WHERE u.username = 'parent01'
UNION ALL
SELECT u.user_id, s.student_id, 'OTHER', N'Đề nghị cập nhật số điện thoại liên hệ của HS0003', N'Phụ huynh muốn cập nhật số điện thoại liên hệ mới cho học sinh.', 'PENDING', DATEADD(DAY, -1, SYSUTCDATETIME()), DATEADD(DAY, -1, SYSUTCDATETIME())
FROM users u
JOIN students s ON s.student_code = 'HS0003'
WHERE u.username = 'parent02'
UNION ALL
SELECT u.user_id, s.student_id, 'GRADE_REVIEW', N'Đề nghị xem lại điểm MAS291 của HS0005', N'Phụ huynh mong được kiểm tra lại điểm thành phần môn MAS291.', 'APPROVED', DATEADD(DAY, -6, SYSUTCDATETIME()), DATEADD(DAY, -4, SYSUTCDATETIME())
FROM users u
JOIN students s ON s.student_code = 'HS0005'
WHERE u.username = 'parent03'
UNION ALL
SELECT u.user_id, s.student_id, 'LEAVE', N'Xin phép cho HS0006 nghỉ buổi sáng thứ Hai', N'Người giám hộ xin phép cho học sinh nghỉ buổi sáng để giải quyết việc gia đình.', 'PENDING', DATEADD(HOUR, -10, SYSUTCDATETIME()), DATEADD(HOUR, -10, SYSUTCDATETIME())
FROM users u
JOIN students s ON s.student_code = 'HS0006'
WHERE u.username = 'hybrid01';
GO

INSERT INTO request_updates (request_id, updated_by_user_id, old_status, new_status, comment, updated_at)
SELECT r.request_id, u.user_id, 'PENDING', 'IN_PROGRESS', N'Nhà trường đang xem xét hồ sơ.', DATEADD(DAY, -1, SYSUTCDATETIME())
FROM requests r
JOIN users u ON u.username = 'admin01'
WHERE r.title = N'Xin phép cho HS0001 nghỉ học ngày 18/04'
UNION ALL
SELECT r.request_id, u.user_id, NULL, 'PENDING', N'Phụ huynh đã gửi yêu cầu.', DATEADD(DAY, -1, SYSUTCDATETIME())
FROM requests r
JOIN users u ON u.username = 'parent02'
WHERE r.title = N'Đề nghị cập nhật số điện thoại liên hệ của HS0003'
UNION ALL
SELECT r.request_id, u.user_id, 'PENDING', 'APPROVED', N'Giảng viên đã xác nhận và đồng ý cho xem lại điểm.', DATEADD(DAY, -4, SYSUTCDATETIME())
FROM requests r
JOIN users u ON u.username = 'admin01'
WHERE r.title = N'Đề nghị xem lại điểm MAS291 của HS0005'
UNION ALL
SELECT r.request_id, u.user_id, NULL, 'PENDING', N'Người giám hộ đã tạo đơn trên mobile.', DATEADD(HOUR, -10, SYSUTCDATETIME())
FROM requests r
JOIN users u ON u.username = 'hybrid01'
WHERE r.title = N'Xin phép cho HS0006 nghỉ buổi sáng thứ Hai';
GO

PRINT N'Sample credentials (all password = 123456):';
PRINT N'admin01 -> ADMIN web';
PRINT N'adminstudent01 -> ADMIN + STUDENT web role picker';
PRINT N'student01..student05 -> STUDENT mobile/web';
PRINT N'parent01..parent03 -> PARENT mobile';
PRINT N'hybrid01 -> STUDENT + PARENT role picker';

-- Repair Vietnamese text for databases created from older mojibake seed files.
UPDATE roles
SET role_name = CASE role_code
    WHEN 'ADMIN' THEN N'Quản trị viên'
    WHEN 'STUDENT' THEN N'Học sinh'
    WHEN 'PARENT' THEN N'Phụ huynh'
    ELSE role_name
END
WHERE role_code IN ('ADMIN', 'STUDENT', 'PARENT');

UPDATE users
SET full_name = CASE username
    WHEN 'admin01' THEN N'Nguyễn Quản Trị'
    WHEN 'adminstudent01' THEN N'Phạm Song Vai Trò'
    WHEN 'student01' THEN N'Trần Minh Anh'
    WHEN 'student02' THEN N'Lê Hải Đăng'
    WHEN 'student03' THEN N'Nguyễn Bảo Ngọc'
    WHEN 'student04' THEN N'Võ Quốc Khánh'
    WHEN 'student05' THEN N'Phan Gia Hân'
    WHEN 'hybrid01' THEN N'Vũ Đa Vai Trò'
    WHEN 'parent01' THEN N'Phạm Thị Lan'
    WHEN 'parent02' THEN N'Lê Văn Quân'
    WHEN 'parent03' THEN N'Ngô Mỹ Duyên'
    ELSE full_name
END
WHERE username IN ('admin01', 'adminstudent01', 'student01', 'student02', 'student03', 'student04', 'student05', 'hybrid01', 'parent01', 'parent02', 'parent03');

UPDATE s
SET address = CASE u.username
    WHEN 'student01' THEN N'Thủ Đức, TP. Hồ Chí Minh'
    WHEN 'student02' THEN N'Quận 7, TP. Hồ Chí Minh'
    WHEN 'student03' THEN N'Bình Thạnh, TP. Hồ Chí Minh'
    WHEN 'student04' THEN N'Quận 3, TP. Hồ Chí Minh'
    WHEN 'student05' THEN N'Gò Vấp, TP. Hồ Chí Minh'
    WHEN 'hybrid01' THEN N'Tân Bình, TP. Hồ Chí Minh'
    WHEN 'adminstudent01' THEN N'Quận 10, TP. Hồ Chí Minh'
    ELSE s.address
END
FROM students s
JOIN users u ON u.user_id = s.user_id;

UPDATE p
SET relationship_label = CASE u.username
        WHEN 'parent01' THEN N'Mẹ'
        WHEN 'parent02' THEN N'Bố'
        WHEN 'parent03' THEN N'Người giám hộ'
        WHEN 'hybrid01' THEN N'Chị gái'
        ELSE p.relationship_label
    END,
    address = CASE u.username
        WHEN 'parent01' THEN N'Thủ Đức, TP. Hồ Chí Minh'
        WHEN 'parent02' THEN N'Bình Thạnh, TP. Hồ Chí Minh'
        WHEN 'parent03' THEN N'Gò Vấp, TP. Hồ Chí Minh'
        WHEN 'hybrid01' THEN N'Tân Bình, TP. Hồ Chí Minh'
        ELSE p.address
    END
FROM parents p
JOIN users u ON u.user_id = p.user_id;
GO

-- END backend/database/05_parent_seed.sql


USE MyFSchools;
GO

IF USER_ID('myfschools_app') IS NULL
BEGIN
    CREATE USER myfschools_app FOR LOGIN myfschools_app;
END
GO

ALTER ROLE db_datareader ADD MEMBER myfschools_app;
ALTER ROLE db_datawriter ADD MEMBER myfschools_app;
GO

SELECT username, full_name FROM users;
SELECT title, content FROM notifications;
SELECT title, content FROM requests;

