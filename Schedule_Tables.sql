-- ============================================================
-- FILE: Schedule_Tables.sql
-- MỤC ĐÍCH: Tạo bảng Subjects + Schedule cho lịch học
-- CHẠY: Trong SSMS trên database SchoolDB (sau SchoolDB_Full.sql)
-- ============================================================

USE SchoolDB;
GO

-- Xóa bảng cũ
IF OBJECT_ID('dbo.Schedule', 'U') IS NOT NULL DROP TABLE dbo.Schedule;
IF OBJECT_ID('dbo.Subjects', 'U') IS NOT NULL DROP TABLE dbo.Subjects;
GO

-- ============================================================
-- BẢNG: Subjects (danh sách môn học)
-- ============================================================
CREATE TABLE Subjects (
    SubjectCode VARCHAR(20)    PRIMARY KEY,
    SubjectName NVARCHAR(200)  NOT NULL,
    Semester    INT            NOT NULL DEFAULT 0   -- Kỳ học trong chương trình (0 = tự chọn)
);
GO

-- ============================================================
-- BẢNG: Schedule (lịch học)
-- 1 dòng = 1 buổi học trong tuần
-- Slot: 1-4 (giờ học cố định)
-- DayOfWeek: 2-7 (Thứ 2 → Thứ 7)
-- ============================================================
CREATE TABLE Schedule (
    ScheduleID   INT            IDENTITY(1,1) PRIMARY KEY,
    StudentID    VARCHAR(20)    NOT NULL,
    SubjectCode  VARCHAR(20)    NOT NULL,
    DayOfWeek    INT            NOT NULL
                 CONSTRAINT CK_Schedule_Day CHECK (DayOfWeek BETWEEN 2 AND 7),
    Slot         INT            NOT NULL
                 CONSTRAINT CK_Schedule_Slot CHECK (Slot BETWEEN 1 AND 4),
    Room         VARCHAR(20)    NOT NULL,            -- DE-212
    Teacher      NVARCHAR(100)  NULL,
    Semester     VARCHAR(10)    NOT NULL DEFAULT 'Spring',
    AcademicYear VARCHAR(20)    NOT NULL DEFAULT '2025-2026',
    CreatedAt    DATETIME       NOT NULL DEFAULT GETDATE(),

    -- FK
    CONSTRAINT FK_Schedule_Subjects
        FOREIGN KEY (SubjectCode) REFERENCES Subjects(SubjectCode),

    -- Unique: 1 SV không thể có 2 môn cùng slot cùng ngày
    CONSTRAINT UQ_Schedule_Slot
        UNIQUE (StudentID, DayOfWeek, Slot, Semester, AcademicYear)
);
GO

CREATE INDEX IX_Schedule_StudentID ON Schedule(StudentID);
GO

-- ============================================================
-- INSERT: 46 MÔN HỌC
-- ============================================================
INSERT INTO Subjects (SubjectCode, SubjectName, Semester) VALUES
    ('GDQP',       N'Military training',                              0),
    ('VOV124',     N'Vovinam 2',                                      0),
    ('VOV134',     N'Vovinam 3',                                      0),
    ('VOV114',     N'Vovinam 1',                                      0),
    ('TRS601',     N'English 6 (University success)',                  0),
    ('TMI101',     N'Traditional musical instrument',                  0),
    ('SSL101c',    N'Academic Skills for University Success',          1),
    ('CSI104',     N'Introduction to Computer Science',                1),
    ('PRF192',     N'Programming Fundamentals',                        1),
    ('MAE101',     N'Mathematics for Engineering',                     1),
    ('CEA201',     N'Computer Organization and Architecture',          1),
    ('PRO192',     N'Object-Oriented Programming',                     2),
    ('MAD101',     N'Discrete mathematics',                            2),
    ('OSG202',     N'Operating Systems',                               2),
    ('SSG104',     N'Communication and In-Group Working Skills',       2),
    ('NWC204',     N'Computer Networking',                             2),
    ('JPD113',     N'Elementary Japanese 1-A1.1',                      3),
    ('CSD201',     N'Data Structures and Algorithms',                  3),
    ('DBI202',     N'Introduction to Databases',                       3),
    ('LAB211',     N'OOP with Java Lab',                               3),
    ('WED201c',    N'Web Design',                                      3),
    ('MAS291',     N'Statistics and Probability',                      4),
    ('JPD123',     N'Elementary Japanese 1-A1.2',                      4),
    ('SWE201c',    N'Introduction to Software Engineering',            4),
    ('IOT102',     N'Internet of Things',                              4),
    ('PRJ301',     N'Java Web Application Development',                4),
    ('ITE302c',    N'Ethics in IT',                                    5),
    ('SWP391',     N'Application development project',                 5),
    ('JPD133',     N'Elementary Japanese 1-A1/A2',                     5),
    ('SWR302',     N'Software Requirement',                            5),
    ('SWT301',     N'Software Testing',                                5),
    ('OJT202',     N'On the job training',                             6),
    ('ENW493c',    N'Research Methods & Academic Writing Skills',       6),
    ('SWD392',     N'SW Architecture and Design',                      7),
    ('SYB302c',    N'Entrepreneurship',                                7),
    ('JPD316',     N'Intermediate Japanese 1-B1/B2',                   7),
    ('PMG201c',    N'Project management',                              7),
    ('MLN111',     N'Philosophy of Marxism - Leninism',                8),
    ('JPD326',     N'Japanese Intermediate 2-B2.1',                    8),
    ('MLN122',     N'Political economics of Marxism - Leninism',       8),
    ('WDU203c',    N'UI/UX Design',                                    8),
    ('PRM393',     N'Mobile Programming',                              8),
    ('SE_GRA_ELE', N'Graduation Elective - Software Engineering',      9),
    ('HCM202',     N'Ho Chi Minh Ideology',                            9),
    ('MLN131',     N'Scientific socialism',                            9),
    ('VNR202',     N'History of Viet Nam Communist Party',             9);
GO

-- ============================================================
-- INSERT: LỊCH HỌC MẪU cho Giáp (HE180600) - Spring 2025-2026
-- Mỗi ngày tối đa 2 slot
-- ============================================================
INSERT INTO Schedule (StudentID, SubjectCode, DayOfWeek, Slot, Room, Teacher, Semester, AcademicYear) VALUES
    -- Thứ 2: PRM393 + SWP391
    ('HE180600', 'PRM393',  2, 1, 'DE-212', N'Nguyễn Văn An',    'Spring', '2025-2026'),
    ('HE180600', 'SWP391',  2, 2, 'DE-305', N'Trần Thị Bình',    'Spring', '2025-2026'),
    -- Thứ 3: SWR302 + JPD113
    ('HE180600', 'SWR302',  3, 3, 'BE-108', N'Lê Minh Cường',    'Spring', '2025-2026'),
    ('HE180600', 'JPD113',  3, 4, 'AL-301', N'Tanaka Yuki',      'Spring', '2025-2026'),
    -- Thứ 4: PRM393 (lab) + SWP391
    ('HE180600', 'PRM393',  4, 1, 'LAB-201', N'Nguyễn Văn An',   'Spring', '2025-2026'),
    ('HE180600', 'SWP391',  4, 2, 'DE-305',  N'Trần Thị Bình',   'Spring', '2025-2026'),
    -- Thứ 5: SWR302 + JPD113
    ('HE180600', 'SWR302',  5, 1, 'BE-108',  N'Lê Minh Cường',   'Spring', '2025-2026'),
    ('HE180600', 'JPD113',  5, 2, 'AL-301',  N'Tanaka Yuki',     'Spring', '2025-2026'),
    -- Thứ 6: PRM393
    ('HE180600', 'PRM393',  6, 3, 'LAB-201', N'Nguyễn Văn An',   'Spring', '2025-2026');
GO

-- Lịch cho Anh (HE180601)
INSERT INTO Schedule (StudentID, SubjectCode, DayOfWeek, Slot, Room, Teacher, Semester, AcademicYear) VALUES
    ('HE180601', 'PRM393',  2, 3, 'DE-212', N'Nguyễn Văn An',    'Spring', '2025-2026'),
    ('HE180601', 'SWP391',  2, 4, 'DE-305', N'Trần Thị Bình',    'Spring', '2025-2026'),
    ('HE180601', 'SWR302',  4, 1, 'BE-108', N'Lê Minh Cường',    'Spring', '2025-2026'),
    ('HE180601', 'PRM393',  4, 2, 'DE-212', N'Nguyễn Văn An',    'Spring', '2025-2026'),
    ('HE180601', 'SWP391',  5, 3, 'DE-305', N'Trần Thị Bình',    'Spring', '2025-2026'),
    ('HE180601', 'SWR302',  6, 1, 'BE-108', N'Lê Minh Cường',    'Spring', '2025-2026');
GO

-- Kiểm tra
PRINT '=== SUBJECTS ===';
SELECT * FROM Subjects ORDER BY Semester, SubjectCode;

PRINT '=== SCHEDULE (HE180600) ===';
SELECT s.*, sub.SubjectName
FROM Schedule s
JOIN Subjects sub ON s.SubjectCode = sub.SubjectCode
WHERE s.StudentID = 'HE180600'
ORDER BY s.DayOfWeek, s.Slot;
GO
