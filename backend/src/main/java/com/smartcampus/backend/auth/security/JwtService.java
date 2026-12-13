package com.smartcampus.backend.auth.security;

import io.jsonwebtoken.Claims;
import io.jsonwebtoken.Jwts;
import io.jsonwebtoken.JwtException;
import io.jsonwebtoken.io.Decoders;
import io.jsonwebtoken.security.Keys;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import javax.crypto.SecretKey;
import java.util.Date;

@Service
public class JwtService {

    private final SecretKey signingKey;
    private final long expirationMs;

    public JwtService(
            @Value("${app.jwt.secret}") String secret,
            @Value("${app.jwt.expiration-ms}") long expirationMs
    ) {
        byte[] keyBytes = Decoders.BASE64.decode(secret);

        this.signingKey = Keys.hmacShaKeyFor(keyBytes);
        this.expirationMs = expirationMs;
    }

    public String generateToken(CustomUserDetails userDetails) {

        return issue(userDetails, System.currentTimeMillis());
    }

    // Renewal needs a still-valid token. Never extend the original session beyond eight hours.
    public String renew(String token, CustomUserDetails user) {
        try {
            Claims claims = extractClaims(token);
            Long start = claims.get("sessionStart", Long.class);
            if (start != null && isTokenValid(token, user)
                    && System.currentTimeMillis() < start + MAX_SESSION_MS) {
                return issue(user, start);
            }
        } catch (JwtException | IllegalArgumentException ignored) {
            // The token may have expired after authentication.
        }
        throw new org.springframework.security.authentication.BadCredentialsException("Session expired");
    }

    private static final long MAX_SESSION_MS = java.time.Duration.ofHours(8).toMillis();

    private String issue(CustomUserDetails userDetails, long start) {
        Date now = new Date();
        Date expiration = new Date(Math.min(now.getTime() + expirationMs, start + MAX_SESSION_MS));

        return Jwts.builder()
                .subject(userDetails.getUsername())
                .claim("sessionStart", start)
                .claim("version", userDetails.getSessionVersion())
                .issuedAt(now)
                .expiration(expiration)
                .signWith(signingKey, Jwts.SIG.HS256)
                .compact();
    }

    public String extractUsername(String token) {
        return extractClaims(token).getSubject();
    }

    public boolean isTokenValid(
            String token,
            CustomUserDetails userDetails
    ) {
        try {
            Claims claims = extractClaims(token);

            return claims.getSubject().equals(userDetails.getUsername())
                    && claims.getExpiration().after(new Date())
                    && Long.valueOf(userDetails.getSessionVersion()).equals(claims.get("version", Long.class))
                    && userDetails.isEnabled();

        } catch (JwtException | IllegalArgumentException ex) {
            return false;
        }
    }

    private Claims extractClaims(String token) {

        return Jwts.parser()
                .verifyWith(signingKey)
                .build()
                .parseSignedClaims(token)
                .getPayload();
    }
}