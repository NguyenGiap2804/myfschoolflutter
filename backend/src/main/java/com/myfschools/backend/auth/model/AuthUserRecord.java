package com.myfschools.backend.auth.model;

public record AuthUserRecord(
        long userId,
        String username,
        String passwordHash,
        String email,
        String phone,
        String fullName,
        String status
) {
}
