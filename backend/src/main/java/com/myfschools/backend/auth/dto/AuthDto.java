package com.myfschools.backend.auth.dto;

import jakarta.validation.constraints.NotBlank;

import java.time.Instant;
import java.util.List;

public final class AuthDto {
    private AuthDto() {
    }

    public record LoginRequest(
            @NotBlank(message = "username is required") String username,
            @NotBlank(message = "password is required") String password,
            String selectedRole
    ) {
    }

    public record RefreshRequest(
            @NotBlank(message = "refreshToken is required") String refreshToken
    ) {
    }

    public record LogoutRequest(
            @NotBlank(message = "refreshToken is required") String refreshToken
    ) {
    }

    public record SelectRoleRequest(
            @NotBlank(message = "refreshToken is required") String refreshToken,
            @NotBlank(message = "roleCode is required") String roleCode
    ) {
    }

    public record TokenBundle(
            String accessToken,
            Instant accessTokenExpiresAt,
            String refreshToken,
            Instant refreshTokenExpiresAt
    ) {
    }

    public record StudentProfile(
            Long studentId,
            String studentCode
    ) {
    }

    public record ParentProfile(
            Long parentId
    ) {
    }

    public record UserProfile(
            long userId,
            String username,
            String fullName,
            String email,
            String phone,
            String activeRole,
            List<String> roles,
            StudentProfile studentProfile,
            ParentProfile parentProfile
    ) {
    }

    public record AuthResponse(
            TokenBundle tokens,
            UserProfile profile
    ) {
    }
}
