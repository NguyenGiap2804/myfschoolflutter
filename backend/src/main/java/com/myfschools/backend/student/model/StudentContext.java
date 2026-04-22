package com.myfschools.backend.student.model;

public record StudentContext(
        long userId,
        long studentId,
        String studentCode,
        String fullName,
        String email,
        String phone,
        String enrollmentStatus
) {
}
