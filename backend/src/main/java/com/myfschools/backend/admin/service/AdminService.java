package com.myfschools.backend.admin.service;

import com.myfschools.backend.admin.dto.AdminDto;
import com.myfschools.backend.admin.repository.JdbcAdminRepository;
import com.myfschools.backend.common.exception.ApiException;
import com.myfschools.backend.common.security.AppUserPrincipal;
import org.springframework.stereotype.Service;

import java.util.Map;
import java.util.Set;

@Service
public class AdminService {
    private static final Set<String> USER_STATUSES = Set.of("ACTIVE", "INACTIVE", "LOCKED");
    private static final Set<String> LINK_RELATIONSHIPS = Set.of("FATHER", "MOTHER", "GUARDIAN", "OTHER");
    private static final Set<String> NOTIFICATION_AUDIENCE_TYPES = Set.of("ALL", "STUDENT", "PARENT", "PARENT_OF_STUDENT");
    private static final Set<String> NOTIFICATION_STATUSES = Set.of("DRAFT", "PUBLISHED", "ARCHIVED");
    private static final Set<String> REQUEST_STATUSES = Set.of("PENDING", "IN_PROGRESS", "APPROVED", "REJECTED");
    private static final Set<String> REQUEST_TYPES = Set.of("LEAVE", "EXAM_DELAY", "GRADE_REVIEW", "OTHER");
    private static final int DEFAULT_PAGE = 1;
    private static final int DEFAULT_SIZE = 20;
    private static final int MAX_SIZE = 100;

    private final JdbcAdminRepository adminRepository;

    public AdminService(JdbcAdminRepository adminRepository) {
        this.adminRepository = adminRepository;
    }

    public AdminDto.Dashboard getDashboard() {
        return new AdminDto.Dashboard(
                adminRepository.countStudents(),
                adminRepository.countParents(),
                adminRepository.countParentLinks(),
                adminRepository.countPendingRequests(),
                adminRepository.countPublishedNotifications(),
                adminRepository.countAttendanceWarnings(),
                adminRepository.findRequests(null, null, null, 1, 5).items(),
                adminRepository.findNotifications("PUBLISHED", null, 1, 5).items()
        );
    }

    public AdminDto.PageResult<AdminDto.StudentItem> getStudents(String keyword, String status, int page, int size) {
        return adminRepository.findStudents(keyword, normalizeUserStatus(status), page, size);
    }

    public AdminDto.StudentDetail getStudentDetail(long studentId) {
        return adminRepository.findStudentDetail(studentId)
                .orElseThrow(() -> ApiException.notFound("Student not found."));
    }

    public void updateStudentStatus(long studentId, AdminDto.UpdateUserStatusRequest request) {
        if (!adminRepository.updateStudentUserStatus(studentId, requireUserStatus(request.status()))) {
            throw ApiException.notFound("Student not found.");
        }
    }

    public AdminDto.PageResult<AdminDto.ParentItem> getParents(String keyword, String status, int page, int size) {
        return adminRepository.findParents(keyword, normalizeUserStatus(status), page, size);
    }

    public AdminDto.ParentDetail getParentDetail(long parentId) {
        return adminRepository.findParentDetail(parentId)
                .orElseThrow(() -> ApiException.notFound("Parent not found."));
    }

    public void updateParentStatus(long parentId, AdminDto.UpdateUserStatusRequest request) {
        if (!adminRepository.updateParentUserStatus(parentId, requireUserStatus(request.status()))) {
            throw ApiException.notFound("Parent not found.");
        }
    }

    public AdminDto.PageResult<AdminDto.ParentLinkItem> getParentLinks(String keyword, int page, int size) {
        return adminRepository.findParentLinks(keyword, page, size);
    }

    public AdminDto.ParentLinkItem createParentLink(AdminDto.CreateParentLinkRequest request) {
        String relationshipType = requireRelationshipType(request.relationshipType());
        if (!adminRepository.parentExists(request.parentId())) {
            throw ApiException.notFound("Parent not found.");
        }
        if (!adminRepository.studentExists(request.studentId())) {
            throw ApiException.notFound("Student not found.");
        }
        if (adminRepository.parentLinkExists(request.parentId(), request.studentId())) {
            throw ApiException.badRequest("Parent-student link already exists.");
        }

        long linkId = adminRepository.createParentLink(
                request.parentId(),
                request.studentId(),
                relationshipType,
                request.primary()
        );

        return adminRepository.findParentLink(linkId)
                .orElseThrow(() -> ApiException.notFound("Parent-student link not found after creation."));
    }

    public void deleteParentLink(long linkId) {
        if (!adminRepository.deleteParentLink(linkId)) {
            throw ApiException.notFound("Parent-student link not found.");
        }
    }

    public AdminDto.PageResult<AdminDto.NotificationItem> getNotifications(String status, String audienceType, int page, int size) {
        return adminRepository.findNotifications(
                normalizeNotificationStatus(status),
                normalizeAudienceType(audienceType),
                page,
                size
        );
    }

    public AdminDto.NotificationItem createNotification(AppUserPrincipal principal, AdminDto.CreateNotificationRequest request) {
        String audienceType = requireAudienceType(request.audienceType());
        String status = request.status() == null || request.status().isBlank()
                ? "PUBLISHED"
                : requireNotificationStatus(request.status());
        Long targetStudentId = resolveTargetStudent(audienceType, request.targetStudentId());

        long notificationId = adminRepository.createNotification(
                principal.getUserId(),
                request.title().trim(),
                request.content().trim(),
                audienceType,
                targetStudentId,
                status
        );

        return adminRepository.findNotificationById(notificationId)
                .orElseThrow(() -> ApiException.notFound("Notification not found after creation."));
    }

    public void publishNotification(long notificationId) {
        ensureNotificationExists(notificationId);
        adminRepository.updateNotificationStatus(notificationId, "PUBLISHED");
    }

    public void archiveNotification(long notificationId) {
        ensureNotificationExists(notificationId);
        adminRepository.updateNotificationStatus(notificationId, "ARCHIVED");
    }

    public AdminDto.PageResult<AdminDto.RequestItem> getRequests(String status, String requestType, Long studentId, int page, int size) {
        return adminRepository.findRequests(
                normalizeRequestStatus(status),
                normalizeRequestType(requestType),
                studentId,
                page,
                size
        );
    }

    public AdminDto.RequestItem getRequestDetail(long requestId) {
        AdminDto.RequestItem item = adminRepository.findRequestById(requestId)
                .orElseThrow(() -> ApiException.notFound("Request not found."));

        return new AdminDto.RequestItem(
                item.requestId(),
                item.studentId(),
                item.studentCode(),
                item.studentName(),
                item.createdByUserId(),
                item.createdByName(),
                item.requestType(),
                item.title(),
                item.content(),
                item.status(),
                item.submittedAt(),
                item.lastUpdatedAt(),
                adminRepository.findRequestUpdates(item.requestId())
        );
    }

    public AdminDto.RequestItem updateRequestStatus(AppUserPrincipal principal, long requestId, AdminDto.UpdateRequestStatusRequest request) {
        AdminDto.RequestItem current = adminRepository.findRequestById(requestId)
                .orElseThrow(() -> ApiException.notFound("Request not found."));

        String newStatus = requireRequestStatus(request.newStatus());
        String comment = request.comment() == null || request.comment().isBlank()
                ? "Admin updated request status."
                : request.comment().trim();

        adminRepository.updateRequestStatus(requestId, newStatus);
        adminRepository.insertRequestUpdate(requestId, principal.getUserId(), current.status(), newStatus, comment);
        return getRequestDetail(requestId);
    }

    public Map<String, Object> paginationMeta(AdminDto.PageResult<?> result, int page, int size) {
        return Map.of("page", page, "size", size, "total", result.total());
    }

    public int normalizePage(Integer page) {
        if (page == null || page < 1) {
            return DEFAULT_PAGE;
        }
        return page;
    }

    public int normalizeSize(Integer size) {
        if (size == null || size < 1) {
            return DEFAULT_SIZE;
        }
        return Math.min(size, MAX_SIZE);
    }

    private String normalizeUserStatus(String status) {
        if (status == null || status.isBlank()) {
            return null;
        }
        return requireUserStatus(status);
    }

    private String requireUserStatus(String status) {
        String normalized = normalize(status);
        if (!USER_STATUSES.contains(normalized)) {
            throw ApiException.badRequest("Unsupported user status.");
        }
        return normalized;
    }

    private String requireRelationshipType(String value) {
        String normalized = normalize(value);
        if (!LINK_RELATIONSHIPS.contains(normalized)) {
            throw ApiException.badRequest("Unsupported relationship type.");
        }
        return normalized;
    }

    private String normalizeAudienceType(String value) {
        if (value == null || value.isBlank()) {
            return null;
        }
        return requireAudienceType(value);
    }

    private String requireAudienceType(String value) {
        String normalized = normalize(value);
        if (!NOTIFICATION_AUDIENCE_TYPES.contains(normalized)) {
            throw ApiException.badRequest("Unsupported audience type.");
        }
        return normalized;
    }

    private String normalizeNotificationStatus(String value) {
        if (value == null || value.isBlank()) {
            return null;
        }
        return requireNotificationStatus(value);
    }

    private String requireNotificationStatus(String value) {
        String normalized = normalize(value);
        if (!NOTIFICATION_STATUSES.contains(normalized)) {
            throw ApiException.badRequest("Unsupported notification status.");
        }
        return normalized;
    }

    private Long resolveTargetStudent(String audienceType, Long targetStudentId) {
        if ("STUDENT".equals(audienceType) || "PARENT_OF_STUDENT".equals(audienceType)) {
            if (targetStudentId == null) {
                throw ApiException.badRequest("targetStudentId is required for the selected audience.");
            }
            if (!adminRepository.studentExists(targetStudentId)) {
                throw ApiException.notFound("Target student not found.");
            }
            return targetStudentId;
        }
        return null;
    }

    private void ensureNotificationExists(long notificationId) {
        adminRepository.findNotificationById(notificationId)
                .orElseThrow(() -> ApiException.notFound("Notification not found."));
    }

    private String normalizeRequestStatus(String value) {
        if (value == null || value.isBlank()) {
            return null;
        }
        return requireRequestStatus(value);
    }

    private String requireRequestStatus(String value) {
        String normalized = normalize(value);
        if (!REQUEST_STATUSES.contains(normalized)) {
            throw ApiException.badRequest("Unsupported request status.");
        }
        return normalized;
    }

    private String normalizeRequestType(String value) {
        if (value == null || value.isBlank()) {
            return null;
        }
        String normalized = normalize(value);
        if (!REQUEST_TYPES.contains(normalized)) {
            throw ApiException.badRequest("Unsupported request type.");
        }
        return normalized;
    }

    private String normalize(String value) {
        return value == null ? null : value.trim().toUpperCase();
    }
}
