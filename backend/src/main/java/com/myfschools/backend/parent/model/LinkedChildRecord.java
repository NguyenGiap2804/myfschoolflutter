package com.myfschools.backend.parent.model;

public record LinkedChildRecord(
        long studentId,
        String studentCode,
        String fullName,
        String enrollmentStatus,
        String relationshipType,
        boolean primary
) {
}
