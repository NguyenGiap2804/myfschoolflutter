package com.myfschools.backend.student.dto;

import jakarta.validation.constraints.NotBlank;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.LocalTime;
import java.util.List;

public final class StudentDto {
    private StudentDto() {
    }

    public record StudentProfile(
            long studentId,
            String studentCode,
            String fullName,
            String email,
            String phone,
            String enrollmentStatus
    ) {
    }

    public record Dashboard(
            StudentProfile profile,
            double currentGpa,
            long absentCount,
            long unreadNotifications,
            long pendingRequests,
            List<ScheduleItem> todaySchedules,
            List<ExamItem> upcomingExams
    ) {
    }

    public record GradeItem(
            long classId,
            String classCode,
            String termCode,
            String subjectCode,
            String subjectName,
            double averageScore,
            String letterGrade,
            double gpaValue,
            String teacherRemark
    ) {
    }

    public record GradeSummary(
            int totalSubjects,
            double averageScore,
            double averageGpa
    ) {
    }

    public record AttendanceItem(
            long attendanceId,
            LocalDate sessionDate,
            int slotNo,
            String subjectCode,
            String subjectName,
            String room,
            String status,
            String note
    ) {
    }

    public record AttendanceSummary(
            long totalSessions,
            long presentCount,
            long absentCount,
            long lateCount,
            long excusedCount,
            double absentRate
    ) {
    }

    public record ScheduleItem(
            long scheduleId,
            String classCode,
            String subjectCode,
            String subjectName,
            int dayOfWeek,
            int slotNo,
            LocalTime startTime,
            LocalTime endTime,
            String room
    ) {
    }

    public record ExamItem(
            long examId,
            String classCode,
            String subjectCode,
            String subjectName,
            String examType,
            LocalDate examDate,
            LocalTime startTime,
            LocalTime endTime,
            String room,
            String note
    ) {
    }

    public record NotificationItem(
            long notificationId,
            String title,
            String content,
            String audienceType,
            LocalDateTime publishedAt,
            boolean read
    ) {
    }

    public record RequestUpdateItem(
            long updateId,
            String oldStatus,
            String newStatus,
            String comment,
            LocalDateTime updatedAt
    ) {
    }

    public record RequestItem(
            long requestId,
            String requestType,
            String title,
            String content,
            String status,
            LocalDateTime submittedAt,
            LocalDateTime lastUpdatedAt,
            List<RequestUpdateItem> updates
    ) {
    }

    public record CreateRequestRequest(
            @NotBlank(message = "requestType is required") String requestType,
            @NotBlank(message = "title is required") String title,
            @NotBlank(message = "content is required") String content
    ) {
    }
}
