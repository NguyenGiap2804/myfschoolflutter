package com.myfschools.backend.admin.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;

import java.time.LocalDateTime;
import java.util.List;

public final class AdminDto {
    private AdminDto() {
    }

    public record PageResult<T>(
            List<T> items,
            long total
    ) {
    }

    public record Dashboard(
            long totalStudents,
            long totalParents,
            long totalParentLinks,
            long pendingRequests,
            long publishedNotifications,
            long attendanceWarnings,
            List<RequestItem> recentRequests,
            List<NotificationItem> latestNotifications
    ) {
    }

    public record StudentItem(
            long studentId,
            long userId,
            String studentCode,
            String fullName,
            String email,
            String phone,
            String enrollmentStatus,
            String userStatus,
            double currentGpa,
            long absentCount,
            long parentCount
    ) {
    }

    public record StudentDetail(
            long studentId,
            long userId,
            String studentCode,
            String fullName,
            String email,
            String phone,
            String gender,
            String address,
            String enrollmentStatus,
            String userStatus,
            int classCount,
            int parentCount,
            double currentGpa,
            long absentCount
    ) {
    }

    public record ParentItem(
            long parentId,
            long userId,
            String fullName,
            String email,
            String phone,
            String relationshipLabel,
            String userStatus,
            long childrenCount
    ) {
    }

    public record ParentDetail(
            long parentId,
            long userId,
            String fullName,
            String email,
            String phone,
            String relationshipLabel,
            String address,
            String userStatus,
            int childrenCount
    ) {
    }

    public record ParentLinkItem(
            long linkId,
            long parentId,
            String parentName,
            String parentEmail,
            long studentId,
            String studentCode,
            String studentName,
            String relationshipType,
            boolean primary
    ) {
    }

    public record NotificationItem(
            long notificationId,
            String title,
            String audienceType,
            String status,
            Long targetStudentId,
            String targetStudentCode,
            String targetStudentName,
            String createdByName,
            LocalDateTime publishedAt
    ) {
    }

    public record RequestItem(
            long requestId,
            long studentId,
            String studentCode,
            String studentName,
            long createdByUserId,
            String createdByName,
            String requestType,
            String title,
            String content,
            String status,
            LocalDateTime submittedAt,
            LocalDateTime lastUpdatedAt,
            List<RequestUpdateItem> updates
    ) {
    }

    public record RequestUpdateItem(
            long updateId,
            long updatedByUserId,
            String updatedByName,
            String oldStatus,
            String newStatus,
            String comment,
            LocalDateTime updatedAt
    ) {
    }

    public record CreateParentLinkRequest(
            @NotNull(message = "parentId is required") Long parentId,
            @NotNull(message = "studentId is required") Long studentId,
            @NotBlank(message = "relationshipType is required") String relationshipType,
            boolean primary
    ) {
    }

    public record CreateNotificationRequest(
            @NotBlank(message = "title is required") String title,
            @NotBlank(message = "content is required") String content,
            @NotBlank(message = "audienceType is required") String audienceType,
            Long targetStudentId,
            String status
    ) {
    }

    public record UpdateRequestStatusRequest(
            @NotBlank(message = "newStatus is required") String newStatus,
            String comment
    ) {
    }

    public record UpdateUserStatusRequest(
            @NotBlank(message = "status is required") String status
    ) {
    }
}
