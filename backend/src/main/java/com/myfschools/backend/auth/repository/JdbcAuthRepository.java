package com.myfschools.backend.auth.repository;

import com.myfschools.backend.auth.model.AuthUserRecord;
import com.myfschools.backend.auth.model.ParentProfileRecord;
import com.myfschools.backend.auth.model.RefreshTokenRecord;
import com.myfschools.backend.auth.model.StudentProfileRecord;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.time.Instant;
import java.util.List;
import java.util.Optional;

@Repository
public class JdbcAuthRepository {
    private final JdbcTemplate jdbcTemplate;

    public JdbcAuthRepository(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    public Optional<AuthUserRecord> findUserByLogin(String login) {
        String sql = """
                SELECT TOP 1 user_id, username, password_hash, email, phone, full_name, status
                FROM users
                WHERE username = ? OR email = ? OR phone = ?
                """;

        return jdbcTemplate.query(sql, (rs, rowNum) -> mapUser(rs), login, login, login)
                .stream()
                .findFirst();
    }

    public Optional<AuthUserRecord> findUserById(long userId) {
        String sql = """
                SELECT TOP 1 user_id, username, password_hash, email, phone, full_name, status
                FROM users
                WHERE user_id = ?
                """;

        return jdbcTemplate.query(sql, (rs, rowNum) -> mapUser(rs), userId)
                .stream()
                .findFirst();
    }

    public List<String> findRoleCodesByUserId(long userId) {
        String sql = """
                SELECT r.role_code
                FROM user_roles ur
                JOIN roles r ON r.role_id = ur.role_id
                WHERE ur.user_id = ?
                ORDER BY r.role_code
                """;
        return jdbcTemplate.queryForList(sql, String.class, userId);
    }

    public Optional<StudentProfileRecord> findStudentProfileByUserId(long userId) {
        String sql = """
                SELECT student_id, student_code
                FROM students
                WHERE user_id = ?
                """;
        return jdbcTemplate.query(sql, (rs, rowNum) ->
                new StudentProfileRecord(rs.getLong("student_id"), rs.getString("student_code")), userId)
                .stream()
                .findFirst();
    }

    public Optional<ParentProfileRecord> findParentProfileByUserId(long userId) {
        String sql = """
                SELECT parent_id
                FROM parents
                WHERE user_id = ?
                """;
        return jdbcTemplate.query(sql, (rs, rowNum) ->
                new ParentProfileRecord(rs.getLong("parent_id")), userId)
                .stream()
                .findFirst();
    }

    public void storeRefreshToken(String tokenId, long userId, String tokenHash, Instant expiresAt) {
        String sql = """
                INSERT INTO refresh_tokens (token_id, user_id, token_hash, expires_at, created_at)
                VALUES (?, ?, ?, ?, SYSUTCDATETIME())
                """;
        jdbcTemplate.update(sql, tokenId, userId, tokenHash, Timestamp.from(expiresAt));
    }

    public Optional<RefreshTokenRecord> findRefreshToken(String tokenId, long userId) {
        String sql = """
                SELECT token_id, user_id, token_hash, expires_at, revoked_at
                FROM refresh_tokens
                WHERE token_id = ? AND user_id = ?
                """;

        return jdbcTemplate.query(sql, (rs, rowNum) -> new RefreshTokenRecord(
                rs.getString("token_id"),
                rs.getLong("user_id"),
                rs.getString("token_hash"),
                rs.getTimestamp("expires_at").toInstant(),
                rs.getTimestamp("revoked_at") == null ? null : rs.getTimestamp("revoked_at").toInstant()
        ), tokenId, userId).stream().findFirst();
    }

    public void revokeRefreshToken(String tokenId) {
        String sql = """
                UPDATE refresh_tokens
                SET revoked_at = SYSUTCDATETIME()
                WHERE token_id = ? AND revoked_at IS NULL
                """;
        jdbcTemplate.update(sql, tokenId);
    }

    private AuthUserRecord mapUser(ResultSet rs) throws SQLException {
        return new AuthUserRecord(
                rs.getLong("user_id"),
                rs.getString("username"),
                rs.getString("password_hash"),
                rs.getString("email"),
                rs.getString("phone"),
                rs.getString("full_name"),
                rs.getString("status")
        );
    }
}
