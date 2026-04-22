package com.myfschools.backend.common.security;

import com.myfschools.backend.common.exception.ApiException;
import io.jsonwebtoken.Claims;
import io.jsonwebtoken.Jwts;
import io.jsonwebtoken.io.Decoders;
import io.jsonwebtoken.security.Keys;
import jakarta.annotation.PostConstruct;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import javax.crypto.SecretKey;
import java.nio.charset.StandardCharsets;
import java.time.Instant;
import java.time.temporal.ChronoUnit;
import java.util.Arrays;
import java.util.Date;
import java.util.List;
import java.util.UUID;

@Service
public class JwtService {
    private static final String CLAIM_UID = "uid";
    private static final String CLAIM_ROLE = "role";
    private static final String CLAIM_ROLES = "roles";
    private static final String CLAIM_TYPE = "type";

    private final String issuer;
    private final String secret;
    private final long accessTokenMinutes;
    private final long refreshTokenDays;

    private SecretKey signingKey;

    public JwtService(
            @Value("${app.security.jwt.issuer}") String issuer,
            @Value("${app.security.jwt.secret}") String secret,
            @Value("${app.security.jwt.access-token-minutes}") long accessTokenMinutes,
            @Value("${app.security.jwt.refresh-token-days}") long refreshTokenDays
    ) {
        this.issuer = issuer;
        this.secret = secret;
        this.accessTokenMinutes = accessTokenMinutes;
        this.refreshTokenDays = refreshTokenDays;
    }

    @PostConstruct
    void init() {
        byte[] secretBytes;
        try {
            secretBytes = Decoders.BASE64.decode(secret);
        } catch (IllegalArgumentException ignored) {
            secretBytes = secret.getBytes(StandardCharsets.UTF_8);
        }

        if (secretBytes.length < 32) {
            throw new IllegalStateException("JWT secret must be at least 32 bytes long.");
        }

        this.signingKey = Keys.hmacShaKeyFor(secretBytes);
    }

    public IssuedToken issueAccessToken(long userId, String username, String activeRole, List<String> roles) {
        return issueToken(userId, username, activeRole, roles, "access", Instant.now().plus(accessTokenMinutes, ChronoUnit.MINUTES));
    }

    public IssuedToken issueRefreshToken(long userId, String username, String activeRole, List<String> roles) {
        return issueToken(userId, username, activeRole, roles, "refresh", Instant.now().plus(refreshTokenDays, ChronoUnit.DAYS));
    }

    public JwtClaims parseAccessToken(String rawToken) {
        JwtClaims claims = parseToken(rawToken);
        if (!"access".equals(claims.tokenType())) {
            throw ApiException.unauthorized("Invalid access token.");
        }
        return claims;
    }

    public JwtClaims parseRefreshToken(String rawToken) {
        JwtClaims claims = parseToken(rawToken);
        if (!"refresh".equals(claims.tokenType())) {
            throw ApiException.unauthorized("Invalid refresh token.");
        }
        return claims;
    }

    private IssuedToken issueToken(long userId, String username, String activeRole, List<String> roles, String tokenType, Instant expiresAt) {
        String tokenId = UUID.randomUUID().toString();
        String token = Jwts.builder()
                .id(tokenId)
                .issuer(issuer)
                .subject(username)
                .claim(CLAIM_UID, userId)
                .claim(CLAIM_ROLE, activeRole)
                .claim(CLAIM_ROLES, String.join(",", roles))
                .claim(CLAIM_TYPE, tokenType)
                .issuedAt(Date.from(Instant.now()))
                .expiration(Date.from(expiresAt))
                .signWith(signingKey)
                .compact();

        return new IssuedToken(tokenId, token, expiresAt);
    }

    private JwtClaims parseToken(String rawToken) {
        Claims claims = Jwts.parser()
                .verifyWith(signingKey)
                .requireIssuer(issuer)
                .build()
                .parseSignedClaims(rawToken)
                .getPayload();

        String rolesCsv = claims.get(CLAIM_ROLES, String.class);
        List<String> roles = rolesCsv == null || rolesCsv.isBlank()
                ? List.of()
                : Arrays.stream(rolesCsv.split(",")).map(String::trim).filter(value -> !value.isBlank()).toList();

        return new JwtClaims(
                claims.getId(),
                claims.get(CLAIM_UID, Long.class),
                claims.getSubject(),
                claims.get(CLAIM_ROLE, String.class),
                roles,
                claims.get(CLAIM_TYPE, String.class),
                claims.getExpiration().toInstant()
        );
    }

    public record IssuedToken(String tokenId, String token, Instant expiresAt) {
    }
}
