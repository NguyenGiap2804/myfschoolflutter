package com.myfschools.backend.admin.repository;

import com.myfschools.backend.admin.dto.AdminDto;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.jdbc.support.GeneratedKeyHolder;
import org.springframework.jdbc.support.KeyHolder;
import org.springframework.stereotype.Repository;

import java.sql.PreparedStatement;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;

@Repository
public class JdbcAdminRepository {
    private final JdbcTemplate jdbcTemplate;

    public JdbcAdminRepository(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    public long countStudents() {
        return queryForLong("SELECT COUNT(*) FROM students");
    }

    public long countParents() {
        return queryForLong("SELECT COUNT(*) FROM parents");
    }

    public long countParentLinks() {
        return queryForLong("SELECT COUNT(*) FROM parent_student_links");
    }

    public long countPendingRequests() {
        return queryForLong("SELECT COUNT(*) FROM requests WHERE status IN ('PENDING', 'IN_PROGRESS')");
    }

    public long countPublishedNotifications() {
        return queryForLong("SELECT COUNT(*) FROM notifications WHERE status = 'PUBLISHED'");
    }

    public long countAttendanceWarnings() {
        String sql = """
                SELECT COUNT(*)
                FROM (
                    SELECT ar.student_id
                    FROM attendance_records ar
                    WHERE ar.status = 'ABSENT'
                    GROUP BY ar.student_id
                    HAVING COUNT(*) >= 1
                ) warning_students
                """;
        return queryForLong(sql);
    }

    public AdminDto.PageResult<AdminDto.StudentItem> findStudents(String keyword, String status, int page, int size) {
        String fromClause = """
                FROM students s
                JOIN users u ON u.user_id = s.user_id
                OUTER APPLY (
                    SELECT COALESCE(AVG(CAST(gs.gpa_value AS FLOAT)), 0) AS current_gpa
                    FROM grade_summaries gs
                    WHERE gs.student_id = s.student_id
                ) gpa
                OUTER APPLY (
                    SELECT COUNT(*) AS absent_count
                    FROM attendance_records ar
                    WHERE ar.student_id = s.student_id AND ar.status = 'ABSENT'
                ) absences
                OUTER APPLY (
                    SELECT COUNT(*) AS parent_count
                    FROM parent_student_links l
                    WHERE l.student_id = s.student_id
                ) parents
                """;

        List<Object> args = new ArrayList<>();
        String whereClause = buildStudentWhereClause(keyword, status, args);
        long total = jdbcTemplate.queryForObject("SELECT COUNT(*) " + fromClause + whereClause, Long.class, args.toArray());

        List<Object> pagedArgs = new ArrayList<>(args);
        pagedArgs.add((page - 1) * size);
        pagedArgs.add(size);

        String sql = """
                SELECT s.student_id, s.user_id, s.student_code, u.full_name, u.email, u.phone,
                       s.enrollment_status, u.status AS user_status,
                       gpa.current_gpa, absences.absent_count, parents.parent_count
                """ + fromClause + whereClause + """
                ORDER BY s.student_code
                OFFSET ? ROWS FETCH NEXT ? ROWS ONLY
                """;

        return new AdminDto.PageResult<>(jdbcTemplate.query(sql, studentItemRowMapper(), pagedArgs.toArray()), total);
    }

    public Optional<AdminDto.StudentDetail> findStudentDetail(long studentId) {
        String sql = """
                SELECT s.student_id, s.user_id, s.student_code, u.full_name, u.email, u.phone,
                       s.gender, s.address, s.enrollment_status, u.status AS user_status,
                       class_counts.class_count, parent_counts.parent_count,
                       gpa.current_gpa, absences.absent_count
                FROM students s
                JOIN users u ON u.user_id = s.user_id
                OUTER APPLY (
                    SELECT COUNT(*) AS class_count
                    FROM class_students cs
                    WHERE cs.student_id = s.student_id
                ) class_counts
                OUTER APPLY (
                    SELECT COUNT(*) AS parent_count
                    FROM parent_student_links l
                    WHERE l.student_id = s.student_id
                ) parent_counts
                OUTER APPLY (
                    SELECT COALESCE(AVG(CAST(gs.gpa_value AS FLOAT)), 0) AS current_gpa
                    FROM grade_summaries gs
                    WHERE gs.student_id = s.student_id
                ) gpa
                OUTER APPLY (
                    SELECT COUNT(*) AS absent_count
                    FROM attendance_records ar
                    WHERE ar.student_id = s.student_id AND ar.status = 'ABSENT'
                ) absences
                WHERE s.student_id = ?
                """;

        return jdbcTemplate.query(sql, (rs, rowNum) -> new AdminDto.StudentDetail(
                rs.getLong("student_id"),
                rs.getLong("user_id"),
                rs.getString("student_code"),
                rs.getString("full_name"),
                rs.getString("email"),
                rs.getString("phone"),
                rs.getString("gender"),
                rs.getString("address"),
                rs.getString("enrollment_status"),
                rs.getString("user_status"),
                rs.getInt("class_count"),
                rs.getInt("parent_count"),
                rs.getDouble("current_gpa"),
                rs.getLong("absent_count")
        ), studentId).stream().findFirst();
    }

    public AdminDto.PageResult<AdminDto.ParentItem> findParents(String keyword, String status, int page, int size) {
        String fromClause = """
                FROM parents p
                JOIN users u ON u.user_id = p.user_id
                OUTER APPLY (
                    SELECT COUNT(*) AS children_count
                    FROM parent_student_links l
                    WHERE l.parent_id = p.parent_id
                ) children
                """;

        List<Object> args = new ArrayList<>();
        String whereClause = buildParentWhereClause(keyword, status, args);
        long total = jdbcTemplate.queryForObject("SELECT COUNT(*) " + fromClause + whereClause, Long.class, args.toArray());

        List<Object> pagedArgs = new ArrayList<>(args);
        pagedArgs.add((page - 1) * size);
        pagedArgs.add(size);

        String sql = """
                SELECT p.parent_id, p.user_id, u.full_name, u.email, u.phone,
                       p.relationship_label, u.status AS user_status, children.children_count
                """ + fromClause + whereClause + """
                ORDER BY u.full_name, p.parent_id
                OFFSET ? ROWS FETCH NEXT ? ROWS ONLY
                """;

        return new AdminDto.PageResult<>(jdbcTemplate.query(sql, parentItemRowMapper(), pagedArgs.toArray()), total);
    }

    public Optional<AdminDto.ParentDetail> findParentDetail(long parentId) {
        String sql = """
                SELECT p.parent_id, p.user_id, u.full_name, u.email, u.phone,
                       p.relationship_label, p.address, u.status AS user_status,
                       children.children_count
                FROM parents p
                JOIN users u ON u.user_id = p.user_id
                OUTER APPLY (
                    SELECT COUNT(*) AS children_count
                    FROM parent_student_links l
                    WHERE l.parent_id = p.parent_id
                ) children
                WHERE p.parent_id = ?
                """;

        return jdbcTemplate.query(sql, (rs, rowNum) -> new AdminDto.ParentDetail(
                rs.getLong("parent_id"),
                rs.getLong("user_id"),
                rs.getString("full_name"),
                rs.getString("email"),
                rs.getString("phone"),
                rs.getString("relationship_label"),
                rs.getString("address"),
                rs.getString("user_status"),
                rs.getInt("children_count")
        ), parentId).stream().findFirst();
    }

    public AdminDto.PageResult<AdminDto.ParentLinkItem> findParentLinks(String keyword, int page, int size) {
        String fromClause = """
                FROM parent_student_links l
                JOIN parents p ON p.parent_id = l.parent_id
                JOIN users pu ON pu.user_id = p.user_id
                JOIN students s ON s.student_id = l.student_id
                JOIN users su ON su.user_id = s.user_id
                """;

        List<Object> args = new ArrayList<>();
        String whereClause = buildParentLinkWhereClause(keyword, args);
        long total = jdbcTemplate.queryForObject("SELECT COUNT(*) " + fromClause + whereClause, Long.class, args.toArray());

        List<Object> pagedArgs = new ArrayList<>(args);
        pagedArgs.add((page - 1) * size);
        pagedArgs.add(size);

        String sql = """
                SELECT l.link_id, p.parent_id, pu.full_name AS parent_name, pu.email AS parent_email,
                       s.student_id, s.student_code, su.full_name AS student_name,
                       l.relationship_type, l.is_primary
                """ + fromClause + whereClause + """
                ORDER BY pu.full_name, s.student_code
                OFFSET ? ROWS FETCH NEXT ? ROWS ONLY
                """;

        return new AdminDto.PageResult<>(jdbcTemplate.query(sql, parentLinkRowMapper(), pagedArgs.toArray()), total);
    }

    public boolean parentExists(long parentId) {
        return exists("SELECT COUNT(*) FROM parents WHERE parent_id = ?", parentId);
    }

    public boolean studentExists(long studentId) {
        return exists("SELECT COUNT(*) FROM students WHERE student_id = ?", studentId);
    }

    public boolean parentLinkExists(long parentId, long studentId) {
        return exists("SELECT COUNT(*) FROM parent_student_links WHERE parent_id = ? AND student_id = ?", parentId, studentId);
    }

    public Optional<AdminDto.ParentLinkItem> findParentLink(long linkId) {
        String sql = """
                SELECT l.link_id, p.parent_id, pu.full_name AS parent_name, pu.email AS parent_email,
                       s.student_id, s.student_code, su.full_name AS student_name,
                       l.relationship_type, l.is_primary
                FROM parent_student_links l
                JOIN parents p ON p.parent_id = l.parent_id
                JOIN users pu ON pu.user_id = p.user_id
                JOIN students s ON s.student_id = l.student_id
                JOIN users su ON su.user_id = s.user_id
                WHERE l.link_id = ?
                """;
        return jdbcTemplate.query(sql, parentLinkRowMapper(), linkId).stream().findFirst();
    }

    public long createParentLink(long parentId, long studentId, String relationshipType, boolean primary) {
        if (primary) {
            clearPrimaryLinksForStudent(studentId);
        }

        String sql = """
                INSERT INTO parent_student_links (parent_id, student_id, relationship_type, is_primary, created_at)
                VALUES (?, ?, ?, ?, SYSUTCDATETIME())
                """;
        KeyHolder keyHolder = new GeneratedKeyHolder();
        jdbcTemplate.update(connection -> {
            PreparedStatement statement = connection.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS);
            statement.setLong(1, parentId);
            statement.setLong(2, studentId);
            statement.setString(3, relationshipType);
            statement.setBoolean(4, primary);
            return statement;
        }, keyHolder);

        Number key = keyHolder.getKey();
        return key == null ? 0 : key.longValue();
    }

    public boolean deleteParentLink(long linkId) {
        return jdbcTemplate.update("DELETE FROM parent_student_links WHERE link_id = ?", linkId) > 0;
    }

    public AdminDto.PageResult<AdminDto.NotificationItem> findNotifications(String status, String audienceType, int page, int size) {
        String fromClause = """
                FROM notifications n
                JOIN users cu ON cu.user_id = n.created_by_user_id
                LEFT JOIN students s ON s.student_id = n.target_student_id
                LEFT JOIN users su ON su.user_id = s.user_id
                """;

        List<Object> args = new ArrayList<>();
        String whereClause = buildNotificationWhereClause(status, audienceType, args);
        long total = jdbcTemplate.queryForObject("SELECT COUNT(*) " + fromClause + whereClause, Long.class, args.toArray());

        List<Object> pagedArgs = new ArrayList<>(args);
        pagedArgs.add((page - 1) * size);
        pagedArgs.add(size);

        String sql = """
                SELECT n.notification_id, n.title, n.audience_type, n.status, n.target_student_id,
                       s.student_code AS target_student_code, su.full_name AS target_student_name,
                       cu.full_name AS created_by_name, n.published_at
                """ + fromClause + whereClause + """
                ORDER BY n.published_at DESC
                OFFSET ? ROWS FETCH NEXT ? ROWS ONLY
                """;

        return new AdminDto.PageResult<>(jdbcTemplate.query(sql, notificationRowMapper(), pagedArgs.toArray()), total);
    }

    public Optional<AdminDto.NotificationItem> findNotificationById(long notificationId) {
        String sql = """
                SELECT n.notification_id, n.title, n.audience_type, n.status, n.target_student_id,
                       s.student_code AS target_student_code, su.full_name AS target_student_name,
                       cu.full_name AS created_by_name, n.published_at
                FROM notifications n
                JOIN users cu ON cu.user_id = n.created_by_user_id
                LEFT JOIN students s ON s.student_id = n.target_student_id
                LEFT JOIN users su ON su.user_id = s.user_id
                WHERE n.notification_id = ?
                """;

        return jdbcTemplate.query(sql, notificationRowMapper(), notificationId).stream().findFirst();
    }

    public long createNotification(long createdByUserId, String title, String content, String audienceType, Long targetStudentId, String status) {
        String sql = """
                INSERT INTO notifications (title, content, audience_type, target_student_id, created_by_user_id, published_at, status)
                VALUES (?, ?, ?, ?, ?, SYSUTCDATETIME(), ?)
                """;

        KeyHolder keyHolder = new GeneratedKeyHolder();
        jdbcTemplate.update(connection -> {
            PreparedStatement statement = connection.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS);
            statement.setString(1, title);
            statement.setString(2, content);
            statement.setString(3, audienceType);
            statement.setObject(4, targetStudentId);
            statement.setLong(5, createdByUserId);
            statement.setString(6, status);
            return statement;
        }, keyHolder);

        Number key = keyHolder.getKey();
        return key == null ? 0 : key.longValue();
    }

    public boolean updateNotificationStatus(long notificationId, String status) {
        String sql = """
                UPDATE notifications
                SET status = ?, published_at = SYSUTCDATETIME()
                WHERE notification_id = ?
                """;
        return jdbcTemplate.update(sql, status, notificationId) > 0;
    }

    public AdminDto.PageResult<AdminDto.RequestItem> findRequests(String status, String requestType, Long studentId, int page, int size) {
        String fromClause = """
                FROM requests r
                JOIN students s ON s.student_id = r.student_id
                JOIN users su ON su.user_id = s.user_id
                JOIN users cu ON cu.user_id = r.created_by_user_id
                """;

        List<Object> args = new ArrayList<>();
        String whereClause = buildRequestWhereClause(status, requestType, studentId, args);
        long total = jdbcTemplate.queryForObject("SELECT COUNT(*) " + fromClause + whereClause, Long.class, args.toArray());

        List<Object> pagedArgs = new ArrayList<>(args);
        pagedArgs.add((page - 1) * size);
        pagedArgs.add(size);

        String sql = """
                SELECT r.request_id, r.student_id, s.student_code, su.full_name AS student_name,
                       r.created_by_user_id, cu.full_name AS created_by_name,
                       r.request_type, r.title, r.content, r.status, r.submitted_at, r.last_updated_at
                """ + fromClause + whereClause + """
                ORDER BY r.submitted_at DESC
                OFFSET ? ROWS FETCH NEXT ? ROWS ONLY
                """;

        return new AdminDto.PageResult<>(jdbcTemplate.query(sql, requestRowMapper(), pagedArgs.toArray()), total);
    }

    public Optional<AdminDto.RequestItem> findRequestById(long requestId) {
        String sql = """
                SELECT r.request_id, r.student_id, s.student_code, su.full_name AS student_name,
                       r.created_by_user_id, cu.full_name AS created_by_name,
                       r.request_type, r.title, r.content, r.status, r.submitted_at, r.last_updated_at
                FROM requests r
                JOIN students s ON s.student_id = r.student_id
                JOIN users su ON su.user_id = s.user_id
                JOIN users cu ON cu.user_id = r.created_by_user_id
                WHERE r.request_id = ?
                """;

        return jdbcTemplate.query(sql, requestRowMapper(), requestId).stream().findFirst();
    }

    public List<AdminDto.RequestUpdateItem> findRequestUpdates(long requestId) {
        String sql = """
                SELECT ru.update_id, ru.updated_by_user_id, u.full_name AS updated_by_name,
                       ru.old_status, ru.new_status, ru.comment, ru.updated_at
                FROM request_updates ru
                JOIN users u ON u.user_id = ru.updated_by_user_id
                WHERE ru.request_id = ?
                ORDER BY ru.updated_at DESC
                """;

        return jdbcTemplate.query(sql, (rs, rowNum) -> new AdminDto.RequestUpdateItem(
                rs.getLong("update_id"),
                rs.getLong("updated_by_user_id"),
                rs.getString("updated_by_name"),
                rs.getString("old_status"),
                rs.getString("new_status"),
                rs.getString("comment"),
                rs.getTimestamp("updated_at").toLocalDateTime()
        ), requestId);
    }

    public void updateRequestStatus(long requestId, String status) {
        jdbcTemplate.update(
                "UPDATE requests SET status = ?, last_updated_at = SYSUTCDATETIME() WHERE request_id = ?",
                status,
                requestId
        );
    }

    public void insertRequestUpdate(long requestId, long updatedByUserId, String oldStatus, String newStatus, String comment) {
        String sql = """
                INSERT INTO request_updates (request_id, updated_by_user_id, old_status, new_status, comment, updated_at)
                VALUES (?, ?, ?, ?, ?, SYSUTCDATETIME())
                """;
        jdbcTemplate.update(sql, requestId, updatedByUserId, oldStatus, newStatus, comment);
    }

    public boolean updateStudentUserStatus(long studentId, String status) {
        String sql = """
                UPDATE u
                SET u.status = ?, u.updated_at = SYSUTCDATETIME()
                FROM users u
                JOIN students s ON s.user_id = u.user_id
                WHERE s.student_id = ?
                """;
        return jdbcTemplate.update(sql, status, studentId) > 0;
    }

    public boolean updateParentUserStatus(long parentId, String status) {
        String sql = """
                UPDATE u
                SET u.status = ?, u.updated_at = SYSUTCDATETIME()
                FROM users u
                JOIN parents p ON p.user_id = u.user_id
                WHERE p.parent_id = ?
                """;
        return jdbcTemplate.update(sql, status, parentId) > 0;
    }

    private long queryForLong(String sql, Object... args) {
        Long value = jdbcTemplate.queryForObject(sql, Long.class, args);
        return value == null ? 0 : value;
    }

    private boolean exists(String sql, Object... args) {
        return queryForLong(sql, args) > 0;
    }

    private void clearPrimaryLinksForStudent(long studentId) {
        jdbcTemplate.update("UPDATE parent_student_links SET is_primary = 0 WHERE student_id = ?", studentId);
    }

    private String buildStudentWhereClause(String keyword, String status, List<Object> args) {
        List<String> conditions = new ArrayList<>();
        if (keyword != null && !keyword.isBlank()) {
            conditions.add("(s.student_code LIKE ? OR u.full_name LIKE ? OR u.email LIKE ?)");
            String value = "%" + keyword.trim() + "%";
            args.add(value);
            args.add(value);
            args.add(value);
        }
        if (status != null && !status.isBlank()) {
            conditions.add("u.status = ?");
            args.add(status);
        }
        return conditions.isEmpty() ? "" : " WHERE " + String.join(" AND ", conditions);
    }

    private String buildParentWhereClause(String keyword, String status, List<Object> args) {
        List<String> conditions = new ArrayList<>();
        if (keyword != null && !keyword.isBlank()) {
            conditions.add("(u.full_name LIKE ? OR u.email LIKE ? OR u.phone LIKE ?)");
            String value = "%" + keyword.trim() + "%";
            args.add(value);
            args.add(value);
            args.add(value);
        }
        if (status != null && !status.isBlank()) {
            conditions.add("u.status = ?");
            args.add(status);
        }
        return conditions.isEmpty() ? "" : " WHERE " + String.join(" AND ", conditions);
    }

    private String buildParentLinkWhereClause(String keyword, List<Object> args) {
        if (keyword == null || keyword.isBlank()) {
            return "";
        }
        String value = "%" + keyword.trim() + "%";
        args.add(value);
        args.add(value);
        args.add(value);
        args.add(value);
        return """
                 WHERE (
                    pu.full_name LIKE ?
                    OR pu.email LIKE ?
                    OR su.full_name LIKE ?
                    OR s.student_code LIKE ?
                 )
                """;
    }

    private String buildNotificationWhereClause(String status, String audienceType, List<Object> args) {
        List<String> conditions = new ArrayList<>();
        if (status != null && !status.isBlank()) {
            conditions.add("n.status = ?");
            args.add(status);
        }
        if (audienceType != null && !audienceType.isBlank()) {
            conditions.add("n.audience_type = ?");
            args.add(audienceType);
        }
        return conditions.isEmpty() ? "" : " WHERE " + String.join(" AND ", conditions);
    }

    private String buildRequestWhereClause(String status, String requestType, Long studentId, List<Object> args) {
        List<String> conditions = new ArrayList<>();
        if (status != null && !status.isBlank()) {
            conditions.add("r.status = ?");
            args.add(status);
        }
        if (requestType != null && !requestType.isBlank()) {
            conditions.add("r.request_type = ?");
            args.add(requestType);
        }
        if (studentId != null) {
            conditions.add("r.student_id = ?");
            args.add(studentId);
        }
        return conditions.isEmpty() ? "" : " WHERE " + String.join(" AND ", conditions);
    }

    private RowMapper<AdminDto.StudentItem> studentItemRowMapper() {
        return (rs, rowNum) -> new AdminDto.StudentItem(
                rs.getLong("student_id"),
                rs.getLong("user_id"),
                rs.getString("student_code"),
                rs.getString("full_name"),
                rs.getString("email"),
                rs.getString("phone"),
                rs.getString("enrollment_status"),
                rs.getString("user_status"),
                rs.getDouble("current_gpa"),
                rs.getLong("absent_count"),
                rs.getLong("parent_count")
        );
    }

    private RowMapper<AdminDto.ParentItem> parentItemRowMapper() {
        return (rs, rowNum) -> new AdminDto.ParentItem(
                rs.getLong("parent_id"),
                rs.getLong("user_id"),
                rs.getString("full_name"),
                rs.getString("email"),
                rs.getString("phone"),
                rs.getString("relationship_label"),
                rs.getString("user_status"),
                rs.getLong("children_count")
        );
    }

    private RowMapper<AdminDto.ParentLinkItem> parentLinkRowMapper() {
        return (rs, rowNum) -> new AdminDto.ParentLinkItem(
                rs.getLong("link_id"),
                rs.getLong("parent_id"),
                rs.getString("parent_name"),
                rs.getString("parent_email"),
                rs.getLong("student_id"),
                rs.getString("student_code"),
                rs.getString("student_name"),
                rs.getString("relationship_type"),
                rs.getBoolean("is_primary")
        );
    }

    private RowMapper<AdminDto.NotificationItem> notificationRowMapper() {
        return (rs, rowNum) -> new AdminDto.NotificationItem(
                rs.getLong("notification_id"),
                rs.getString("title"),
                rs.getString("audience_type"),
                rs.getString("status"),
                rs.getObject("target_student_id") == null ? null : rs.getLong("target_student_id"),
                rs.getString("target_student_code"),
                rs.getString("target_student_name"),
                rs.getString("created_by_name"),
                rs.getTimestamp("published_at").toLocalDateTime()
        );
    }

    private RowMapper<AdminDto.RequestItem> requestRowMapper() {
        return (rs, rowNum) -> new AdminDto.RequestItem(
                rs.getLong("request_id"),
                rs.getLong("student_id"),
                rs.getString("student_code"),
                rs.getString("student_name"),
                rs.getLong("created_by_user_id"),
                rs.getString("created_by_name"),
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
