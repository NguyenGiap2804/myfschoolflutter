package com.myfschools.backend.student.repository;

import com.myfschools.backend.student.dto.StudentDto;
import com.myfschools.backend.student.model.StudentContext;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.jdbc.support.GeneratedKeyHolder;
import org.springframework.jdbc.support.KeyHolder;
import org.springframework.stereotype.Repository;

import java.sql.PreparedStatement;
import java.sql.Statement;
import java.time.LocalDate;
import java.util.List;
import java.util.Optional;

@Repository
public class JdbcStudentRepository {
    private final JdbcTemplate jdbcTemplate;

    public JdbcStudentRepository(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    public Optional<StudentContext> findStudentContextByUserId(long userId) {
        String sql = """
                SELECT u.user_id, s.student_id, s.student_code, u.full_name, u.email, u.phone, s.enrollment_status
                FROM users u
                JOIN students s ON s.user_id = u.user_id
                WHERE u.user_id = ?
                """;

        return jdbcTemplate.query(sql, studentContextRowMapper(), userId).stream().findFirst();
    }

    public long countUnreadNotifications(long userId, long studentId) {
        String sql = """
                SELECT COUNT(*)
                FROM notifications n
                LEFT JOIN notification_reads nr
                    ON nr.notification_id = n.notification_id AND nr.user_id = ?
                WHERE n.status = 'PUBLISHED'
                  AND nr.notification_id IS NULL
                  AND (
                      n.audience_type = 'ALL'
                      OR n.audience_type = 'STUDENT'
                      OR (n.target_student_id = ? AND n.audience_type = 'STUDENT')
                  )
                """;

        return jdbcTemplate.queryForObject(sql, Long.class, userId, studentId);
    }

    public long countPendingRequests(long studentId) {
        String sql = "SELECT COUNT(*) FROM requests WHERE student_id = ? AND status IN ('PENDING', 'IN_PROGRESS')";
        return jdbcTemplate.queryForObject(sql, Long.class, studentId);
    }

    public long countAbsences(long studentId, String termCode) {
        StringBuilder sql = new StringBuilder("""
                SELECT COUNT(*)
                FROM attendance_records ar
                JOIN attendance_sessions ats ON ats.session_id = ar.session_id
                JOIN classes c ON c.class_id = ats.class_id
                JOIN academic_terms t ON t.term_id = c.term_id
                WHERE ar.student_id = ?
                  AND ar.status = 'ABSENT'
                """);

        if (termCode != null && !termCode.isBlank()) {
            sql.append(" AND t.term_code = ? ");
            return jdbcTemplate.queryForObject(sql.toString(), Long.class, studentId, termCode);
        }

        return jdbcTemplate.queryForObject(sql.toString(), Long.class, studentId);
    }

    public double calculateCurrentGpa(long studentId, String termCode) {
        StringBuilder sql = new StringBuilder("""
                SELECT COALESCE(AVG(CAST(gs.gpa_value AS FLOAT)), 0)
                FROM grade_summaries gs
                JOIN classes c ON c.class_id = gs.class_id
                JOIN academic_terms t ON t.term_id = c.term_id
                WHERE gs.student_id = ?
                """);

        if (termCode != null && !termCode.isBlank()) {
            sql.append(" AND t.term_code = ? ");
            return jdbcTemplate.queryForObject(sql.toString(), Double.class, studentId, termCode);
        }

        return jdbcTemplate.queryForObject(sql.toString(), Double.class, studentId);
    }

    public List<StudentDto.ScheduleItem> findTodaySchedules(long studentId, int dayOfWeek) {
        String sql = """
                SELECT sch.schedule_id, c.class_code, sub.subject_code, sub.subject_name, sch.day_of_week,
                       sch.slot_no, sch.start_time, sch.end_time, sch.room
                FROM class_schedules sch
                JOIN classes c ON c.class_id = sch.class_id
                JOIN subjects sub ON sub.subject_id = c.subject_id
                JOIN class_students cs ON cs.class_id = c.class_id
                WHERE cs.student_id = ?
                  AND sch.day_of_week = ?
                ORDER BY sch.slot_no
                """;

        return jdbcTemplate.query(sql, scheduleRowMapper(), studentId, dayOfWeek);
    }

    public List<StudentDto.ExamItem> findUpcomingExams(long studentId, int limit) {
        String sql = """
                SELECT TOP (?) e.exam_id, c.class_code, sub.subject_code, sub.subject_name, e.exam_type,
                       e.exam_date, e.start_time, e.end_time, e.room, e.note
                FROM exam_schedules e
                JOIN classes c ON c.class_id = e.class_id
                JOIN subjects sub ON sub.subject_id = c.subject_id
                JOIN class_students cs ON cs.class_id = c.class_id
                WHERE cs.student_id = ?
                  AND e.exam_date >= CAST(SYSUTCDATETIME() AS DATE)
                ORDER BY e.exam_date, e.start_time
                """;

        return jdbcTemplate.query(sql, examRowMapper(), limit, studentId);
    }

    public List<StudentDto.GradeItem> findGrades(long studentId, String termCode) {
        StringBuilder sql = new StringBuilder("""
                SELECT gs.class_id, c.class_code, t.term_code, sub.subject_code, sub.subject_name,
                       gs.average_score, gs.letter_grade, gs.gpa_value, gs.teacher_remark
                FROM grade_summaries gs
                JOIN classes c ON c.class_id = gs.class_id
                JOIN subjects sub ON sub.subject_id = c.subject_id
                JOIN academic_terms t ON t.term_id = c.term_id
                WHERE gs.student_id = ?
                """);

        if (termCode != null && !termCode.isBlank()) {
            sql.append(" AND t.term_code = ? ");
        }
        sql.append(" ORDER BY t.term_code DESC, sub.subject_code ");

        return termCode != null && !termCode.isBlank()
                ? jdbcTemplate.query(sql.toString(), gradeRowMapper(), studentId, termCode)
                : jdbcTemplate.query(sql.toString(), gradeRowMapper(), studentId);
    }

    public StudentDto.GradeSummary findGradeSummary(long studentId, String termCode) {
        StringBuilder sql = new StringBuilder("""
                SELECT COUNT(*) AS total_subjects,
                       COALESCE(AVG(CAST(gs.average_score AS FLOAT)), 0) AS average_score,
                       COALESCE(AVG(CAST(gs.gpa_value AS FLOAT)), 0) AS average_gpa
                FROM grade_summaries gs
                JOIN classes c ON c.class_id = gs.class_id
                JOIN academic_terms t ON t.term_id = c.term_id
                WHERE gs.student_id = ?
                """);

        if (termCode != null && !termCode.isBlank()) {
            sql.append(" AND t.term_code = ? ");
            return jdbcTemplate.queryForObject(sql.toString(),
                    (rs, rowNum) -> new StudentDto.GradeSummary(
                            rs.getInt("total_subjects"),
                            rs.getDouble("average_score"),
                            rs.getDouble("average_gpa")
                    ),
                    studentId,
                    termCode);
        }

        return jdbcTemplate.queryForObject(sql.toString(),
                (rs, rowNum) -> new StudentDto.GradeSummary(
                        rs.getInt("total_subjects"),
                        rs.getDouble("average_score"),
                        rs.getDouble("average_gpa")
                ),
                studentId);
    }

    public List<StudentDto.AttendanceItem> findAttendance(long studentId, String termCode) {
        StringBuilder sql = new StringBuilder("""
                SELECT ar.attendance_id, ats.session_date, ats.slot_no, sub.subject_code, sub.subject_name,
                       ats.room, ar.status, ar.note
                FROM attendance_records ar
                JOIN attendance_sessions ats ON ats.session_id = ar.session_id
                JOIN classes c ON c.class_id = ats.class_id
                JOIN subjects sub ON sub.subject_id = c.subject_id
                JOIN academic_terms t ON t.term_id = c.term_id
                WHERE ar.student_id = ?
                """);

        if (termCode != null && !termCode.isBlank()) {
            sql.append(" AND t.term_code = ? ");
        }
        sql.append(" ORDER BY ats.session_date DESC, ats.slot_no DESC ");

        return termCode != null && !termCode.isBlank()
                ? jdbcTemplate.query(sql.toString(), attendanceRowMapper(), studentId, termCode)
                : jdbcTemplate.query(sql.toString(), attendanceRowMapper(), studentId);
    }

    public StudentDto.AttendanceSummary findAttendanceSummary(long studentId, String termCode) {
        StringBuilder sql = new StringBuilder("""
                SELECT COUNT(*) AS total_sessions,
                       SUM(CASE WHEN ar.status = 'PRESENT' THEN 1 ELSE 0 END) AS present_count,
                       SUM(CASE WHEN ar.status = 'ABSENT' THEN 1 ELSE 0 END) AS absent_count,
                       SUM(CASE WHEN ar.status = 'LATE' THEN 1 ELSE 0 END) AS late_count,
                       SUM(CASE WHEN ar.status = 'EXCUSED' THEN 1 ELSE 0 END) AS excused_count
                FROM attendance_records ar
                JOIN attendance_sessions ats ON ats.session_id = ar.session_id
                JOIN classes c ON c.class_id = ats.class_id
                JOIN academic_terms t ON t.term_id = c.term_id
                WHERE ar.student_id = ?
                """);

        Object[] args;
        if (termCode != null && !termCode.isBlank()) {
            sql.append(" AND t.term_code = ? ");
            args = new Object[]{studentId, termCode};
        } else {
            args = new Object[]{studentId};
        }

        return jdbcTemplate.queryForObject(sql.toString(), (rs, rowNum) -> {
            long total = rs.getLong("total_sessions");
            long absent = rs.getLong("absent_count");
            double absentRate = total == 0 ? 0 : (double) absent / total;

            return new StudentDto.AttendanceSummary(
                    total,
                    rs.getLong("present_count"),
                    absent,
                    rs.getLong("late_count"),
                    rs.getLong("excused_count"),
                    absentRate
            );
        }, args);
    }

    public List<StudentDto.ScheduleItem> findSchedules(long studentId, String termCode) {
        StringBuilder sql = new StringBuilder("""
                SELECT sch.schedule_id, c.class_code, sub.subject_code, sub.subject_name, sch.day_of_week,
                       sch.slot_no, sch.start_time, sch.end_time, sch.room
                FROM class_schedules sch
                JOIN classes c ON c.class_id = sch.class_id
                JOIN subjects sub ON sub.subject_id = c.subject_id
                JOIN academic_terms t ON t.term_id = c.term_id
                JOIN class_students cs ON cs.class_id = c.class_id
                WHERE cs.student_id = ?
                """);

        if (termCode != null && !termCode.isBlank()) {
            sql.append(" AND t.term_code = ? ");
        }
        sql.append(" ORDER BY sch.day_of_week, sch.slot_no ");

        return termCode != null && !termCode.isBlank()
                ? jdbcTemplate.query(sql.toString(), scheduleRowMapper(), studentId, termCode)
                : jdbcTemplate.query(sql.toString(), scheduleRowMapper(), studentId);
    }

    public List<StudentDto.ExamItem> findExams(long studentId, String termCode) {
        StringBuilder sql = new StringBuilder("""
                SELECT e.exam_id, c.class_code, sub.subject_code, sub.subject_name, e.exam_type,
                       e.exam_date, e.start_time, e.end_time, e.room, e.note
                FROM exam_schedules e
                JOIN classes c ON c.class_id = e.class_id
                JOIN subjects sub ON sub.subject_id = c.subject_id
                JOIN academic_terms t ON t.term_id = c.term_id
                JOIN class_students cs ON cs.class_id = c.class_id
                WHERE cs.student_id = ?
                """);

        if (termCode != null && !termCode.isBlank()) {
            sql.append(" AND t.term_code = ? ");
        }
        sql.append(" ORDER BY e.exam_date, e.start_time ");

        return termCode != null && !termCode.isBlank()
                ? jdbcTemplate.query(sql.toString(), examRowMapper(), studentId, termCode)
                : jdbcTemplate.query(sql.toString(), examRowMapper(), studentId);
    }

    public List<StudentDto.NotificationItem> findNotifications(long userId, long studentId) {
        String sql = """
                SELECT n.notification_id, n.title, n.content, n.audience_type, n.published_at,
                       CASE WHEN nr.notification_id IS NULL THEN 0 ELSE 1 END AS is_read
                FROM notifications n
                LEFT JOIN notification_reads nr
                    ON nr.notification_id = n.notification_id AND nr.user_id = ?
                WHERE n.status = 'PUBLISHED'
                  AND (
                      n.audience_type = 'ALL'
                      OR n.audience_type = 'STUDENT'
                      OR (n.target_student_id = ? AND n.audience_type = 'STUDENT')
                  )
                ORDER BY n.published_at DESC
                """;

        return jdbcTemplate.query(sql, (rs, rowNum) -> new StudentDto.NotificationItem(
                rs.getLong("notification_id"),
                rs.getString("title"),
                rs.getString("content"),
                rs.getString("audience_type"),
                rs.getTimestamp("published_at").toLocalDateTime(),
                rs.getInt("is_read") == 1
        ), userId, studentId);
    }

    public boolean notificationVisibleToStudent(long notificationId, long studentId) {
        String sql = """
                SELECT COUNT(*)
                FROM notifications n
                WHERE n.notification_id = ?
                  AND n.status = 'PUBLISHED'
                  AND (
                      n.audience_type = 'ALL'
                      OR n.audience_type = 'STUDENT'
                      OR (n.target_student_id = ? AND n.audience_type = 'STUDENT')
                  )
                """;

        Long count = jdbcTemplate.queryForObject(sql, Long.class, notificationId, studentId);
        return count != null && count > 0;
    }

    public void markNotificationRead(long notificationId, long userId) {
        String sql = """
                IF NOT EXISTS (
                    SELECT 1 FROM notification_reads WHERE notification_id = ? AND user_id = ?
                )
                BEGIN
                    INSERT INTO notification_reads (notification_id, user_id, read_at)
                    VALUES (?, ?, SYSUTCDATETIME())
                END
                """;
        jdbcTemplate.update(sql, notificationId, userId, notificationId, userId);
    }

    public List<StudentDto.RequestItem> findRequests(long studentId) {
        String sql = """
                SELECT request_id, request_type, title, content, status, submitted_at, last_updated_at
                FROM requests
                WHERE student_id = ?
                ORDER BY submitted_at DESC
                """;

        return jdbcTemplate.query(sql, requestRowMapper(false), studentId);
    }

    public Optional<StudentDto.RequestItem> findRequestById(long requestId, long studentId) {
        String sql = """
                SELECT request_id, request_type, title, content, status, submitted_at, last_updated_at
                FROM requests
                WHERE request_id = ? AND student_id = ?
                """;

        return jdbcTemplate.query(sql, requestRowMapper(true), requestId, studentId).stream().findFirst();
    }

    public List<StudentDto.RequestUpdateItem> findRequestUpdates(long requestId) {
        String sql = """
                SELECT update_id, old_status, new_status, comment, updated_at
                FROM request_updates
                WHERE request_id = ?
                ORDER BY updated_at DESC
                """;

        return jdbcTemplate.query(sql, (rs, rowNum) -> new StudentDto.RequestUpdateItem(
                rs.getLong("update_id"),
                rs.getString("old_status"),
                rs.getString("new_status"),
                rs.getString("comment"),
                rs.getTimestamp("updated_at").toLocalDateTime()
        ), requestId);
    }

    public long createRequest(long userId, long studentId, String requestType, String title, String content) {
        String sql = """
                INSERT INTO requests (created_by_user_id, student_id, request_type, title, content, status, submitted_at, last_updated_at)
                VALUES (?, ?, ?, ?, ?, 'PENDING', SYSUTCDATETIME(), SYSUTCDATETIME())
                """;

        KeyHolder keyHolder = new GeneratedKeyHolder();
        jdbcTemplate.update(connection -> {
            PreparedStatement statement = connection.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS);
            statement.setLong(1, userId);
            statement.setLong(2, studentId);
            statement.setString(3, requestType);
            statement.setString(4, title);
            statement.setString(5, content);
            return statement;
        }, keyHolder);

        Number key = keyHolder.getKey();
        return key == null ? 0 : key.longValue();
    }

    public void insertRequestUpdate(long requestId, long userId, String oldStatus, String newStatus, String comment) {
        String sql = """
                INSERT INTO request_updates (request_id, updated_by_user_id, old_status, new_status, comment, updated_at)
                VALUES (?, ?, ?, ?, ?, SYSUTCDATETIME())
                """;
        jdbcTemplate.update(sql, requestId, userId, oldStatus, newStatus, comment);
    }

    private RowMapper<StudentContext> studentContextRowMapper() {
        return (rs, rowNum) -> new StudentContext(
                rs.getLong("user_id"),
                rs.getLong("student_id"),
                rs.getString("student_code"),
                rs.getString("full_name"),
                rs.getString("email"),
                rs.getString("phone"),
                rs.getString("enrollment_status")
        );
    }

    private RowMapper<StudentDto.ScheduleItem> scheduleRowMapper() {
        return (rs, rowNum) -> new StudentDto.ScheduleItem(
                rs.getLong("schedule_id"),
                rs.getString("class_code"),
                rs.getString("subject_code"),
                rs.getString("subject_name"),
                rs.getInt("day_of_week"),
                rs.getInt("slot_no"),
                rs.getTime("start_time").toLocalTime(),
                rs.getTime("end_time").toLocalTime(),
                rs.getString("room")
        );
    }

    private RowMapper<StudentDto.ExamItem> examRowMapper() {
        return (rs, rowNum) -> new StudentDto.ExamItem(
                rs.getLong("exam_id"),
                rs.getString("class_code"),
                rs.getString("subject_code"),
                rs.getString("subject_name"),
                rs.getString("exam_type"),
                rs.getDate("exam_date").toLocalDate(),
                rs.getTime("start_time").toLocalTime(),
                rs.getTime("end_time").toLocalTime(),
                rs.getString("room"),
                rs.getString("note")
        );
    }

    private RowMapper<StudentDto.GradeItem> gradeRowMapper() {
        return (rs, rowNum) -> new StudentDto.GradeItem(
                rs.getLong("class_id"),
                rs.getString("class_code"),
                rs.getString("term_code"),
                rs.getString("subject_code"),
                rs.getString("subject_name"),
                rs.getDouble("average_score"),
                rs.getString("letter_grade"),
                rs.getDouble("gpa_value"),
                rs.getString("teacher_remark")
        );
    }

    private RowMapper<StudentDto.AttendanceItem> attendanceRowMapper() {
        return (rs, rowNum) -> new StudentDto.AttendanceItem(
                rs.getLong("attendance_id"),
                rs.getDate("session_date").toLocalDate(),
                rs.getInt("slot_no"),
                rs.getString("subject_code"),
                rs.getString("subject_name"),
                rs.getString("room"),
                rs.getString("status"),
                rs.getString("note")
        );
    }

    private RowMapper<StudentDto.RequestItem> requestRowMapper(boolean withUpdatesPlaceholder) {
        return (rs, rowNum) -> new StudentDto.RequestItem(
                rs.getLong("request_id"),
                rs.getString("request_type"),
                rs.getString("title"),
                rs.getString("content"),
                rs.getString("status"),
                rs.getTimestamp("submitted_at").toLocalDateTime(),
                rs.getTimestamp("last_updated_at").toLocalDateTime(),
                List.of()
        );
    }
}
