package com.myfschools.backend.auth.service;

import com.myfschools.backend.auth.dto.AuthDto;
import com.myfschools.backend.auth.model.AuthUserRecord;
import com.myfschools.backend.auth.model.ParentProfileRecord;
import com.myfschools.backend.auth.model.RefreshTokenRecord;
import com.myfschools.backend.auth.model.StudentProfileRecord;
import com.myfschools.backend.auth.repository.JdbcAuthRepository;
import com.myfschools.backend.common.exception.ApiException;
import com.myfschools.backend.common.security.AppUserPrincipal;
import com.myfschools.backend.common.security.JwtClaims;
import com.myfschools.backend.common.security.JwtService;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.time.Instant;
import java.util.HexFormat;
import java.util.List;

@Service
public class AuthService {
    private final JdbcAuthRepository authRepository;
    private final PasswordEncoder passwordEncoder;
    private final JwtService jwtService;

    public AuthService(JdbcAuthRepository authRepository, PasswordEncoder passwordEncoder, JwtService jwtService) {
        this.authRepository = authRepository;
        this.passwordEncoder = passwordEncoder;
        this.jwtService = jwtService;
    }

    public AuthDto.AuthResponse login(AuthDto.LoginRequest request) {
        AuthUserRecord user = authRepository.findUserByLogin(request.username())
                .orElseThrow(() -> ApiException.unauthorized("Invalid username or password."));

        ensureActive(user.status());
        if (!passwordEncoder.matches(request.password(), user.passwordHash())) {
            throw ApiException.unauthorized("Invalid username or password.");
        }

        List<String> roles = authRepository.findRoleCodesByUserId(user.userId());
        if (roles.isEmpty()) {
            throw ApiException.forbidden("User does not have any assigned role.");
        }

        String activeRole = resolveActiveRole(roles, request.selectedRole());
        return issueTokens(user, roles, activeRole);
    }

    public AuthDto.AuthResponse refresh(AuthDto.RefreshRequest request) {
        JwtClaims claims = jwtService.parseRefreshToken(request.refreshToken());
        validateRefreshToken(claims, request.refreshToken());

        AuthUserRecord user = authRepository.findUserByLogin(claims.username())
                .orElseThrow(() -> ApiException.unauthorized("User no longer exists."));
        ensureActive(user.status());

        authRepository.revokeRefreshToken(claims.tokenId());
        return issueTokens(user, authRepository.findRoleCodesByUserId(user.userId()), claims.activeRole());
    }

    public AuthDto.AuthResponse selectRole(AuthDto.SelectRoleRequest request) {
        JwtClaims claims = jwtService.parseRefreshToken(request.refreshToken());
        validateRefreshToken(claims, request.refreshToken());

        AuthUserRecord user = authRepository.findUserByLogin(claims.username())
                .orElseThrow(() -> ApiException.unauthorized("User no longer exists."));
        ensureActive(user.status());

        List<String> roles = authRepository.findRoleCodesByUserId(user.userId());
        String activeRole = resolveActiveRole(roles, request.roleCode());

        authRepository.revokeRefreshToken(claims.tokenId());
        return issueTokens(user, roles, activeRole);
    }

    public void logout(AuthDto.LogoutRequest request) {
        JwtClaims claims = jwtService.parseRefreshToken(request.refreshToken());
        authRepository.revokeRefreshToken(claims.tokenId());
    }

    public AuthDto.UserProfile me(AppUserPrincipal principal) {
        AuthUserRecord user = authRepository.findUserById(principal.getUserId())
                .orElseThrow(() -> ApiException.unauthorized("User no longer exists."));
        List<String> roles = authRepository.findRoleCodesByUserId(principal.getUserId());
        StudentProfileRecord studentProfileRecord = authRepository.findStudentProfileByUserId(principal.getUserId()).orElse(null);
        ParentProfileRecord parentProfileRecord = authRepository.findParentProfileByUserId(principal.getUserId()).orElse(null);

        return new AuthDto.UserProfile(
                user.userId(),
                user.username(),
                user.fullName(),
                user.email(),
                user.phone(),
                principal.getActiveRole(),
                roles,
                studentProfileRecord == null ? null : new AuthDto.StudentProfile(studentProfileRecord.studentId(), studentProfileRecord.studentCode()),
                parentProfileRecord == null ? null : new AuthDto.ParentProfile(parentProfileRecord.parentId())
        );
    }

    private AuthDto.AuthResponse issueTokens(AuthUserRecord user, List<String> roles, String activeRole) {
        JwtService.IssuedToken accessToken = jwtService.issueAccessToken(user.userId(), user.username(), activeRole, roles);
        JwtService.IssuedToken refreshToken = jwtService.issueRefreshToken(user.userId(), user.username(), activeRole, roles);

        authRepository.storeRefreshToken(
                refreshToken.tokenId(),
                user.userId(),
                sha256(refreshToken.token()),
                refreshToken.expiresAt()
        );

        StudentProfileRecord studentProfileRecord = authRepository.findStudentProfileByUserId(user.userId()).orElse(null);
        ParentProfileRecord parentProfileRecord = authRepository.findParentProfileByUserId(user.userId()).orElse(null);

        AuthDto.UserProfile profile = new AuthDto.UserProfile(
                user.userId(),
                user.username(),
                user.fullName(),
                user.email(),
                user.phone(),
                activeRole,
                roles,
                studentProfileRecord == null ? null : new AuthDto.StudentProfile(studentProfileRecord.studentId(), studentProfileRecord.studentCode()),
                parentProfileRecord == null ? null : new AuthDto.ParentProfile(parentProfileRecord.parentId())
        );

        AuthDto.TokenBundle tokenBundle = new AuthDto.TokenBundle(
                accessToken.token(),
                accessToken.expiresAt(),
                refreshToken.token(),
                refreshToken.expiresAt()
        );

        return new AuthDto.AuthResponse(tokenBundle, profile);
    }

    private void validateRefreshToken(JwtClaims claims, String rawToken) {
        RefreshTokenRecord refreshTokenRecord = authRepository.findRefreshToken(claims.tokenId(), claims.userId())
                .orElseThrow(() -> ApiException.unauthorized("Refresh token is not recognized."));

        if (refreshTokenRecord.revokedAt() != null) {
            throw ApiException.unauthorized("Refresh token has been revoked.");
        }
        if (refreshTokenRecord.expiresAt().isBefore(Instant.now())) {
            throw ApiException.unauthorized("Refresh token has expired.");
        }
        if (!refreshTokenRecord.tokenHash().equals(sha256(rawToken))) {
            throw ApiException.unauthorized("Refresh token is invalid.");
        }
    }

    private void ensureActive(String status) {
        if (!"ACTIVE".equalsIgnoreCase(status)) {
            throw ApiException.forbidden("User account is not active.");
        }
    }

    private String resolveActiveRole(List<String> roles, String selectedRole) {
        if (selectedRole == null || selectedRole.isBlank()) {
            return roles.get(0);
        }

        String normalized = selectedRole.trim().toUpperCase();
        if (!roles.contains(normalized)) {
            throw ApiException.forbidden("Selected role is not assigned to this account.");
        }

        return normalized;
    }

    private String sha256(String value) {
        try {
            MessageDigest digest = MessageDigest.getInstance("SHA-256");
            byte[] hash = digest.digest(value.getBytes(StandardCharsets.UTF_8));
            return HexFormat.of().formatHex(hash);
        } catch (NoSuchAlgorithmException exception) {
            throw new IllegalStateException("SHA-256 is not available.", exception);
        }
    }
}
