package com.myfschools.backend.student.controller;

import com.myfschools.backend.common.api.ApiResponse;
import com.myfschools.backend.common.security.AppUserPrincipal;
import com.myfschools.backend.student.dto.StudentDto;
import com.myfschools.backend.student.service.StudentService;
import jakarta.validation.Valid;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@RestController
@RequestMapping("/api/students/me")
public class StudentController {
    private final StudentService studentService;

    public StudentController(StudentService studentService) {
        this.studentService = studentService;
    }

    @GetMapping("/dashboard")
    public ApiResponse<StudentDto.Dashboard> dashboard(
            @AuthenticationPrincipal AppUserPrincipal principal,
            @RequestParam(required = false) String termCode
    ) {
        return ApiResponse.success(studentService.getDashboard(principal, termCode), "Student dashboard.");
    }

    @GetMapping("/profile")
    public ApiResponse<StudentDto.StudentProfile> profile(@AuthenticationPrincipal AppUserPrincipal principal) {
        return ApiResponse.success(studentService.getProfile(principal), "Student profile.");
    }

    @GetMapping("/grades")
    public ApiResponse<List<StudentDto.GradeItem>> grades(
            @AuthenticationPrincipal AppUserPrincipal principal,
            @RequestParam(required = false) String termCode
    ) {
        return ApiResponse.success(studentService.getGrades(principal, termCode), "Student grades.");
    }

    @GetMapping("/grade-summary")
    public ApiResponse<StudentDto.GradeSummary> gradeSummary(
            @AuthenticationPrincipal AppUserPrincipal principal,
            @RequestParam(required = false) String termCode
    ) {
        return ApiResponse.success(studentService.getGradeSummary(principal, termCode), "Student grade summary.");
    }

    @GetMapping("/attendance")
    public ApiResponse<List<StudentDto.AttendanceItem>> attendance(
            @AuthenticationPrincipal AppUserPrincipal principal,
            @RequestParam(required = false) String termCode
    ) {
        return ApiResponse.success(studentService.getAttendance(principal, termCode), "Student attendance.");
    }

    @GetMapping("/attendance-summary")
    public ApiResponse<StudentDto.AttendanceSummary> attendanceSummary(
            @AuthenticationPrincipal AppUserPrincipal principal,
            @RequestParam(required = false) String termCode
    ) {
        return ApiResponse.success(studentService.getAttendanceSummary(principal, termCode), "Student attendance summary.");
    }

    @GetMapping("/schedules")
    public ApiResponse<List<StudentDto.ScheduleItem>> schedules(
            @AuthenticationPrincipal AppUserPrincipal principal,
            @RequestParam(required = false) String termCode
    ) {
        return ApiResponse.success(studentService.getSchedules(principal, termCode), "Student schedules.");
    }

    @GetMapping("/exams")
    public ApiResponse<List<StudentDto.ExamItem>> exams(
            @AuthenticationPrincipal AppUserPrincipal principal,
            @RequestParam(required = false) String termCode
    ) {
        return ApiResponse.success(studentService.getExams(principal, termCode), "Student exams.");
    }

    @GetMapping("/notifications")
    public ApiResponse<List<StudentDto.NotificationItem>> notifications(@AuthenticationPrincipal AppUserPrincipal principal) {
        return ApiResponse.success(studentService.getNotifications(principal), "Student notifications.");
    }

    @PostMapping("/notifications/{notificationId}/read")
    public ApiResponse<Void> markNotificationRead(
            @AuthenticationPrincipal AppUserPrincipal principal,
            @PathVariable long notificationId
    ) {
        studentService.markNotificationRead(principal, notificationId);
        return ApiResponse.success(null, "Notification marked as read.");
    }

    @GetMapping("/requests")
    public ApiResponse<List<StudentDto.RequestItem>> requests(@AuthenticationPrincipal AppUserPrincipal principal) {
        return ApiResponse.success(studentService.getRequests(principal), "Student requests.");
    }

    @PostMapping("/requests")
    public ApiResponse<StudentDto.RequestItem> createRequest(
            @AuthenticationPrincipal AppUserPrincipal principal,
            @Valid @RequestBody StudentDto.CreateRequestRequest request
    ) {
        return ApiResponse.success(studentService.createRequest(principal, request), "Request created.");
    }

    @GetMapping("/requests/{requestId}")
    public ApiResponse<StudentDto.RequestItem> requestDetail(
            @AuthenticationPrincipal AppUserPrincipal principal,
            @PathVariable long requestId
    ) {
        return ApiResponse.success(studentService.getRequestById(principal, requestId), "Student request detail.");
    }
}
