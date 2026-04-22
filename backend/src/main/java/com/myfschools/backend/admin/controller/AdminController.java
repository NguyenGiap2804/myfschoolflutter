package com.myfschools.backend.admin.controller;

import com.myfschools.backend.admin.dto.AdminDto;
import com.myfschools.backend.admin.service.AdminService;
import com.myfschools.backend.common.api.ApiResponse;
import com.myfschools.backend.common.security.AppUserPrincipal;
import jakarta.validation.Valid;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PatchMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@RestController
@RequestMapping("/api/admin")
public class AdminController {
    private final AdminService adminService;

    public AdminController(AdminService adminService) {
        this.adminService = adminService;
    }

    @GetMapping("/dashboard")
    public ApiResponse<AdminDto.Dashboard> dashboard() {
        return ApiResponse.success(adminService.getDashboard(), "Admin dashboard.");
    }

    @GetMapping("/students")
    public ApiResponse<List<AdminDto.StudentItem>> students(
            @RequestParam(required = false) String keyword,
            @RequestParam(required = false) String status,
            @RequestParam(required = false) Integer page,
            @RequestParam(required = false) Integer size
    ) {
        int resolvedPage = adminService.normalizePage(page);
        int resolvedSize = adminService.normalizeSize(size);
        AdminDto.PageResult<AdminDto.StudentItem> result = adminService.getStudents(keyword, status, resolvedPage, resolvedSize);
        return ApiResponse.success(result.items(), "Admin students.", adminService.paginationMeta(result, resolvedPage, resolvedSize));
    }

    @GetMapping("/students/{studentId}")
    public ApiResponse<AdminDto.StudentDetail> studentDetail(@PathVariable long studentId) {
        return ApiResponse.success(adminService.getStudentDetail(studentId), "Admin student detail.");
    }

    @PatchMapping("/students/{studentId}/status")
    public ApiResponse<Void> updateStudentStatus(
            @PathVariable long studentId,
            @Valid @RequestBody AdminDto.UpdateUserStatusRequest request
    ) {
        adminService.updateStudentStatus(studentId, request);
        return ApiResponse.success(null, "Student status updated.");
    }

    @GetMapping("/parents")
    public ApiResponse<List<AdminDto.ParentItem>> parents(
            @RequestParam(required = false) String keyword,
            @RequestParam(required = false) String status,
            @RequestParam(required = false) Integer page,
            @RequestParam(required = false) Integer size
    ) {
        int resolvedPage = adminService.normalizePage(page);
        int resolvedSize = adminService.normalizeSize(size);
        AdminDto.PageResult<AdminDto.ParentItem> result = adminService.getParents(keyword, status, resolvedPage, resolvedSize);
        return ApiResponse.success(result.items(), "Admin parents.", adminService.paginationMeta(result, resolvedPage, resolvedSize));
    }

    @GetMapping("/parents/{parentId}")
    public ApiResponse<AdminDto.ParentDetail> parentDetail(@PathVariable long parentId) {
        return ApiResponse.success(adminService.getParentDetail(parentId), "Admin parent detail.");
    }

    @PatchMapping("/parents/{parentId}/status")
    public ApiResponse<Void> updateParentStatus(
            @PathVariable long parentId,
            @Valid @RequestBody AdminDto.UpdateUserStatusRequest request
    ) {
        adminService.updateParentStatus(parentId, request);
        return ApiResponse.success(null, "Parent status updated.");
    }

    @GetMapping("/parent-links")
    public ApiResponse<List<AdminDto.ParentLinkItem>> parentLinks(
            @RequestParam(required = false) String keyword,
            @RequestParam(required = false) Integer page,
            @RequestParam(required = false) Integer size
    ) {
        int resolvedPage = adminService.normalizePage(page);
        int resolvedSize = adminService.normalizeSize(size);
        AdminDto.PageResult<AdminDto.ParentLinkItem> result = adminService.getParentLinks(keyword, resolvedPage, resolvedSize);
        return ApiResponse.success(result.items(), "Admin parent links.", adminService.paginationMeta(result, resolvedPage, resolvedSize));
    }

    @PostMapping("/parent-links")
    public ApiResponse<AdminDto.ParentLinkItem> createParentLink(@Valid @RequestBody AdminDto.CreateParentLinkRequest request) {
        return ApiResponse.success(adminService.createParentLink(request), "Parent-student link created.");
    }

    @DeleteMapping("/parent-links/{linkId}")
    public ApiResponse<Void> deleteParentLink(@PathVariable long linkId) {
        adminService.deleteParentLink(linkId);
        return ApiResponse.success(null, "Parent-student link deleted.");
    }

    @GetMapping("/notifications")
    public ApiResponse<List<AdminDto.NotificationItem>> notifications(
            @RequestParam(required = false) String status,
            @RequestParam(required = false) String audienceType,
            @RequestParam(required = false) Integer page,
            @RequestParam(required = false) Integer size
    ) {
        int resolvedPage = adminService.normalizePage(page);
        int resolvedSize = adminService.normalizeSize(size);
        AdminDto.PageResult<AdminDto.NotificationItem> result =
                adminService.getNotifications(status, audienceType, resolvedPage, resolvedSize);
        return ApiResponse.success(result.items(), "Admin notifications.", adminService.paginationMeta(result, resolvedPage, resolvedSize));
    }

    @PostMapping("/notifications")
    public ApiResponse<AdminDto.NotificationItem> createNotification(
            @AuthenticationPrincipal AppUserPrincipal principal,
            @Valid @RequestBody AdminDto.CreateNotificationRequest request
    ) {
        return ApiResponse.success(adminService.createNotification(principal, request), "Notification created.");
    }

    @PatchMapping("/notifications/{notificationId}/publish")
    public ApiResponse<Void> publishNotification(@PathVariable long notificationId) {
        adminService.publishNotification(notificationId);
        return ApiResponse.success(null, "Notification published.");
    }

    @PatchMapping("/notifications/{notificationId}/archive")
    public ApiResponse<Void> archiveNotification(@PathVariable long notificationId) {
        adminService.archiveNotification(notificationId);
        return ApiResponse.success(null, "Notification archived.");
    }

    @GetMapping("/requests")
    public ApiResponse<List<AdminDto.RequestItem>> requests(
            @RequestParam(required = false) String status,
            @RequestParam(required = false) String requestType,
            @RequestParam(required = false) Long studentId,
            @RequestParam(required = false) Integer page,
            @RequestParam(required = false) Integer size
    ) {
        int resolvedPage = adminService.normalizePage(page);
        int resolvedSize = adminService.normalizeSize(size);
        AdminDto.PageResult<AdminDto.RequestItem> result =
                adminService.getRequests(status, requestType, studentId, resolvedPage, resolvedSize);
        return ApiResponse.success(result.items(), "Admin requests.", adminService.paginationMeta(result, resolvedPage, resolvedSize));
    }

    @GetMapping("/requests/{requestId}")
    public ApiResponse<AdminDto.RequestItem> requestDetail(@PathVariable long requestId) {
        return ApiResponse.success(adminService.getRequestDetail(requestId), "Admin request detail.");
    }

    @PostMapping("/requests/{requestId}/updates")
    public ApiResponse<AdminDto.RequestItem> updateRequestStatus(
            @AuthenticationPrincipal AppUserPrincipal principal,
            @PathVariable long requestId,
            @Valid @RequestBody AdminDto.UpdateRequestStatusRequest request
    ) {
        return ApiResponse.success(adminService.updateRequestStatus(principal, requestId, request), "Request updated.");
    }
}
