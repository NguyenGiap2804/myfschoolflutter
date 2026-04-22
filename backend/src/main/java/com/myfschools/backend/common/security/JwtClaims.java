package com.myfschools.backend.common.security;

import java.time.Instant;
import java.util.List;

public record JwtClaims(
        String tokenId,
        long userId,
        String username,
        String activeRole,
        List<String> roles,
        String tokenType,
        Instant expiresAt
) {
}
