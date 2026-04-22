package com.myfschools.backend.parent.dto;

import com.myfschools.backend.student.dto.StudentDto;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;

import java.time.LocalDateTime;
import java.util.List;

public final class ParentDto {
    private ParentDto() {
    }

    public record ParentProfile(
            long parentId,
            String fullName,
            String email,
            String phone
    ) {
    }

    public record LinkedChild(
            long studentId,
            String studentCode,
            String fullName,
            String enrollmentStatus,
            String relationshipType,
            boolean primary,
            double currentGpa,
            long absentCount,
            boolean attendanceWarning
    ) {
    }

    public record Dashboard(
            ParentProfile profile,
            long unreadNotifications,
            long pendingRequests,
            List<LinkedChild> children
    ) {
    }

    public record ChildOverview(
            LinkedChild child,
            StudentDto.GradeSummary gradeSummary,
            StudentDto.AttendanceSummary attendanceSummary,
            List<StudentDto.ScheduleItem> todaySchedules,
            List<StudentDto.ExamItem> upcomingExams
    ) {
    }

    public record NotificationItem(
            long notificationId,
            String title,
            String content,
            String audienceType,
            Long targetStudentId,
            String targetStudentCode,
            String targetStudentName,
            LocalDateTime publishedAt,
            boolean read
    ) {
    }

    public record RequestItem(
            long requestId,
            long studentId,
            String studentCode,
            String studentName,
            String requestType,
            String title,
            String content,
            String status,
            LocalDateTime submittedAt,
            LocalDateTime lastUpdatedAt,
            List<StudentDto.RequestUpdateItem> updates
    ) {
    }

    public record CreateRequestRequest(
            @NotNull(message = "studentId is required") Long studentId,
            @NotBlank(message = "requestType is required") String requestType,
            @NotBlank(message = "title is required") String title,
            @NotBlank(message = "content is required") String content
    ) {
    }
}
