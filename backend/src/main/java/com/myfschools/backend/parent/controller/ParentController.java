package com.myfschools.backend.parent.controller;

import com.myfschools.backend.common.api.ApiResponse;
import com.myfschools.backend.common.security.AppUserPrincipal;
import com.myfschools.backend.parent.dto.ParentDto;
import com.myfschools.backend.parent.service.ParentService;
import com.myfschools.backend.student.dto.StudentDto;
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
@RequestMapping("/api/parents/me")
public class ParentController {
    private final ParentService parentService;

    public ParentController(ParentService parentService) {
        this.parentService = parentService;
    }

    @GetMapping("/dashboard")
    public ApiResponse<ParentDto.Dashboard> dashboard(
            @AuthenticationPrincipal AppUserPrincipal principal,
            @RequestParam(required = false) String termCode
    ) {
        return ApiResponse.success(parentService.getDashboard(principal, termCode), "Parent dashboard.");
    }

    @GetMapping("/children")
    public ApiResponse<List<ParentDto.LinkedChild>> children(
            @AuthenticationPrincipal AppUserPrincipal principal,
            @RequestParam(required = false) String termCode
    ) {
        return ApiResponse.success(parentService.getChildren(principal, termCode), "Linked children.");
    }

    @GetMapping("/children/{studentId}/overview")
    public ApiResponse<ParentDto.ChildOverview> childOverview(
            @AuthenticationPrincipal AppUserPrincipal principal,
            @PathVariable long studentId,
            @RequestParam(required = false) String termCode
    ) {
        return ApiResponse.success(parentService.getChildOverview(principal, studentId, termCode), "Child overview.");
    }

    @GetMapping("/children/{studentId}/grades")
    public ApiResponse<List<StudentDto.GradeItem>> childGrades(
            @AuthenticationPrincipal AppUserPrincipal principal,
            @PathVariable long studentId,
            @RequestParam(required = false) String termCode
    ) {
        return ApiResponse.success(parentService.getChildGrades(principal, studentId, termCode), "Child grades.");
    }

    @GetMapping("/children/{studentId}/attendance")
    public ApiResponse<List<StudentDto.AttendanceItem>> childAttendance(
            @AuthenticationPrincipal AppUserPrincipal principal,
            @PathVariable long studentId,
            @RequestParam(required = false) String termCode
    ) {
        return ApiResponse.success(parentService.getChildAttendance(principal, studentId, termCode), "Child attendance.");
    }

    @GetMapping("/children/{studentId}/attendance-summary")
    public ApiResponse<StudentDto.AttendanceSummary> childAttendanceSummary(
            @AuthenticationPrincipal AppUserPrincipal principal,
            @PathVariable long studentId,
            @RequestParam(required = false) String termCode
    ) {
        return ApiResponse.success(parentService.getChildAttendanceSummary(principal, studentId, termCode), "Child attendance summary.");
    }

    @GetMapping("/children/{studentId}/schedules")
    public ApiResponse<List<StudentDto.ScheduleItem>> childSchedules(
            @AuthenticationPrincipal AppUserPrincipal principal,
            @PathVariable long studentId,
            @RequestParam(required = false) String termCode
    ) {
        return ApiResponse.success(parentService.getChildSchedules(principal, studentId, termCode), "Child schedules.");
    }

    @GetMapping("/children/{studentId}/exams")
    public ApiResponse<List<StudentDto.ExamItem>> childExams(
            @AuthenticationPrincipal AppUserPrincipal principal,
            @PathVariable long studentId,
            @RequestParam(required = false) String termCode
    ) {
        return ApiResponse.success(parentService.getChildExams(principal, studentId, termCode), "Child exams.");
    }

    @GetMapping("/notifications")
    public ApiResponse<List<ParentDto.NotificationItem>> notifications(@AuthenticationPrincipal AppUserPrincipal principal) {
        return ApiResponse.success(parentService.getNotifications(principal), "Parent notifications.");
    }

    @PostMapping("/notifications/{notificationId}/read")
    public ApiResponse<Void> markNotificationRead(
            @AuthenticationPrincipal AppUserPrincipal principal,
            @PathVariable long notificationId
    ) {
        parentService.markNotificationRead(principal, notificationId);
        return ApiResponse.success(null, "Notification marked as read.");
    }

    @GetMapping("/requests")
    public ApiResponse<List<ParentDto.RequestItem>> requests(@AuthenticationPrincipal AppUserPrincipal principal) {
        return ApiResponse.success(parentService.getRequests(principal), "Parent requests.");
    }

    @PostMapping("/requests")
    public ApiResponse<ParentDto.RequestItem> createRequest(
            @AuthenticationPrincipal AppUserPrincipal principal,
            @Valid @RequestBody ParentDto.CreateRequestRequest request
    ) {
        return ApiResponse.success(parentService.createRequest(principal, request), "Parent request created.");
    }

    @GetMapping("/requests/{requestId}")
    public ApiResponse<ParentDto.RequestItem> requestDetail(
            @AuthenticationPrincipal AppUserPrincipal principal,
            @PathVariable long requestId
    ) {
        return ApiResponse.success(parentService.getRequestById(principal, requestId), "Parent request detail.");
    }
}
