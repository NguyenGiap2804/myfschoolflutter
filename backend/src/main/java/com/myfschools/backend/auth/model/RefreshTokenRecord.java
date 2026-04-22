package com.myfschools.backend.auth.model;

import java.time.Instant;

public record RefreshTokenRecord(
        String tokenId,
        long userId,
        String tokenHash,
        Instant expiresAt,
        Instant revokedAt
) {
}
