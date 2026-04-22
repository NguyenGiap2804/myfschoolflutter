package com.myfschools.backend.parent.repository;

import com.myfschools.backend.parent.dto.ParentDto;
import com.myfschools.backend.parent.model.LinkedChildRecord;
import com.myfschools.backend.parent.model.ParentContext;
import com.myfschools.backend.parent.model.ParentRequestRow;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public class JdbcParentRepository {
    private final JdbcTemplate jdbcTemplate;

    public JdbcParentRepository(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    public Optional<ParentContext> findParentContextByUserId(long userId) {
        String sql = """
                SELECT u.user_id, p.parent_id, u.full_name, u.email, u.phone
                FROM users u
                JOIN parents p ON p.user_id = u.user_id
                WHERE u.user_id = ?
                """;

        return jdbcTemplate.query(sql, (rs, rowNum) -> new ParentContext(
                rs.getLong("user_id"),
                rs.getLong("parent_id"),
                rs.getString("full_name"),
                rs.getString("email"),
                rs.getString("phone")
        ), userId).stream().findFirst();
    }

    public List<LinkedChildRecord> findLinkedChildren(long parentId) {
        String sql = """
                SELECT s.student_id, s.student_code, u.full_name, s.enrollment_status,
                       l.relationship_type, l.is_primary
                FROM parent_student_links l
                JOIN students s ON s.student_id = l.student_id
                JOIN users u ON u.user_id = s.user_id
                WHERE l.parent_id = ?
                ORDER BY l.is_primary DESC, s.student_code
                """;

        return jdbcTemplate.query(sql, (rs, rowNum) -> new LinkedChildRecord(
                rs.getLong("student_id"),
                rs.getString("student_code"),
                rs.getString("full_name"),
                rs.getString("enrollment_status"),
                rs.getString("relationship_type"),
                rs.getBoolean("is_primary")
        ), parentId);
    }

    public boolean isStudentLinked(long parentId, long studentId) {
        String sql = "SELECT COUNT(*) FROM parent_student_links WHERE parent_id = ? AND student_id = ?";
        Long count = jdbcTemplate.queryForObject(sql, Long.class, parentId, studentId);
        return count != null && count > 0;
    }

    public long countUnreadNotifications(long userId, long parentId) {
        String sql = """
                SELECT COUNT(DISTINCT n.notification_id)
                FROM notifications n
                LEFT JOIN notification_reads nr
                    ON nr.notification_id = n.notification_id AND nr.user_id = ?
                LEFT JOIN parent_student_links l
                    ON l.parent_id = ? AND l.student_id = n.target_student_id
                WHERE n.status = 'PUBLISHED'
                  AND nr.notification_id IS NULL
                  AND (
                      n.audience_type = 'ALL'
                      OR n.audience_type = 'PARENT'
                      OR (n.audience_type = 'PARENT_OF_STUDENT' AND l.link_id IS NOT NULL)
                  )
                """;

        return jdbcTemplate.queryForObject(sql, Long.class, userId, parentId);
    }

    public List<ParentDto.NotificationItem> findNotifications(long userId, long parentId) {
        String sql = """
                SELECT DISTINCT n.notification_id, n.title, n.content, n.audience_type, n.target_student_id,
                       su.student_code AS target_student_code, uu.full_name AS target_student_name,
                       n.published_at,
                       CASE WHEN nr.notification_id IS NULL THEN 0 ELSE 1 END AS is_read
                FROM notifications n
                LEFT JOIN notification_reads nr
                    ON nr.notification_id = n.notification_id AND nr.user_id = ?
                LEFT JOIN parent_student_links l
                    ON l.parent_id = ? AND l.student_id = n.target_student_id
                LEFT JOIN students su ON su.student_id = n.target_student_id
                LEFT JOIN users uu ON uu.user_id = su.user_id
                WHERE n.status = 'PUBLISHED'
                  AND (
                      n.audience_type = 'ALL'
                      OR n.audience_type = 'PARENT'
                      OR (n.audience_type = 'PARENT_OF_STUDENT' AND l.link_id IS NOT NULL)
                  )
                ORDER BY n.published_at DESC
                """;

        return jdbcTemplate.query(sql, (rs, rowNum) -> new ParentDto.NotificationItem(
                rs.getLong("notification_id"),
                rs.getString("title"),
                rs.getString("content"),
                rs.getString("audience_type"),
                rs.getObject("target_student_id") == null ? null : rs.getLong("target_student_id"),
                rs.getString("target_student_code"),
                rs.getString("target_student_name"),
                rs.getTimestamp("published_at").toLocalDateTime(),
                rs.getInt("is_read") == 1
        ), userId, parentId);
    }

    public boolean notificationVisibleToParent(long notificationId, long parentId) {
        String sql = """
                SELECT COUNT(*)
                FROM notifications n
                LEFT JOIN parent_student_links l
                    ON l.parent_id = ? AND l.student_id = n.target_student_id
                WHERE n.notification_id = ?
                  AND n.status = 'PUBLISHED'
                  AND (
                      n.audience_type = 'ALL'
                      OR n.audience_type = 'PARENT'
                      OR (n.audience_type = 'PARENT_OF_STUDENT' AND l.link_id IS NOT NULL)
                  )
                """;

        Long count = jdbcTemplate.queryForObject(sql, Long.class, parentId, notificationId);
        return count != null && count > 0;
    }

    public List<ParentRequestRow> findRequests(long userId) {
        String sql = """
                SELECT r.request_id, r.student_id, s.student_code, u.full_name AS student_name,
                       r.request_type, r.title, r.content, r.status, r.submitted_at, r.last_updated_at
                FROM requests r
                JOIN students s ON s.student_id = r.student_id
                JOIN users u ON u.user_id = s.user_id
                WHERE r.created_by_user_id = ?
                ORDER BY r.submitted_at DESC
                """;

        return jdbcTemplate.query(sql, (rs, rowNum) -> new ParentRequestRow(
                rs.getLong("request_id"),
                rs.getLong("student_id"),
                rs.getString("student_code"),
                rs.getString("student_name"),
                rs.getString("request_type"),
                rs.getString("title"),
                rs.getString("content"),
                rs.getString("status"),
                rs.getTimestamp("submitted_at").toLocalDateTime(),
                rs.getTimestamp("last_updated_at").toLocalDateTime()
        ), userId);
    }

    public Optional<ParentRequestRow> findRequestById(long userId, long requestId) {
        String sql = """
                SELECT r.request_id, r.student_id, s.student_code, u.full_name AS student_name,
                       r.request_type, r.title, r.content, r.status, r.submitted_at, r.last_updated_at
                FROM requests r
                JOIN students s ON s.student_id = r.student_id
                JOIN users u ON u.user_id = s.user_id
                WHERE r.created_by_user_id = ? AND r.request_id = ?
                """;

        return jdbcTemplate.query(sql, (rs, rowNum) -> new ParentRequestRow(
                rs.getLong("request_id"),
                rs.getLong("student_id"),
                rs.getString("student_code"),
                rs.getString("student_name"),
                rs.getString("request_type"),
                rs.getString("title"),
                rs.getString("content"),
                rs.getString("status"),
                rs.getTimestamp("submitted_at").toLocalDateTime(),
                rs.getTimestamp("last_updated_at").toLocalDateTime()
        ), userId, requestId).stream().findFirst();
    }

    public long countPendingRequests(long userId) {
        String sql = "SELECT COUNT(*) FROM requests WHERE created_by_user_id = ? AND status IN ('PENDING', 'IN_PROGRESS')";
        return jdbcTemplate.queryForObject(sql, Long.class, userId);
    }
}
