package com.myfschools.backend.parent.model;

import java.time.LocalDateTime;

public record ParentRequestRow(
        long requestId,
        long studentId,
        String studentCode,
        String studentName,
        String requestType,
        String title,
        String content,
        String status,
        LocalDateTime submittedAt,
        LocalDateTime lastUpdatedAt
) {
}
