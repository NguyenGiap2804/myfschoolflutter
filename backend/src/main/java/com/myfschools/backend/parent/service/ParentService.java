package com.myfschools.backend.parent.service;

import com.myfschools.backend.common.exception.ApiException;
import com.myfschools.backend.common.security.AppUserPrincipal;
import com.myfschools.backend.parent.dto.ParentDto;
import com.myfschools.backend.parent.model.LinkedChildRecord;
import com.myfschools.backend.parent.model.ParentContext;
import com.myfschools.backend.parent.model.ParentRequestRow;
import com.myfschools.backend.parent.repository.JdbcParentRepository;
import com.myfschools.backend.student.dto.StudentDto;
import com.myfschools.backend.student.repository.JdbcStudentRepository;
import org.springframework.stereotype.Service;

import java.time.DayOfWeek;
import java.time.LocalDate;
import java.util.List;
import java.util.Set;

@Service
public class ParentService {
    private static final Set<String> REQUEST_TYPES = Set.of("LEAVE", "EXAM_DELAY", "GRADE_REVIEW", "OTHER");

    private final JdbcParentRepository parentRepository;
    private final JdbcStudentRepository studentRepository;

    public ParentService(JdbcParentRepository parentRepository, JdbcStudentRepository studentRepository) {
        this.parentRepository = parentRepository;
        this.studentRepository = studentRepository;
    }

    public ParentDto.Dashboard getDashboard(AppUserPrincipal principal, String termCode) {
        ParentContext context = requireParentContext(principal.getUserId());
        List<ParentDto.LinkedChild> children = buildLinkedChildren(context.parentId(), termCode);

        return new ParentDto.Dashboard(
                toProfile(context),
                parentRepository.countUnreadNotifications(context.userId(), context.parentId()),
                parentRepository.countPendingRequests(context.userId()),
                children
        );
    }

    public List<ParentDto.LinkedChild> getChildren(AppUserPrincipal principal, String termCode) {
        ParentContext context = requireParentContext(principal.getUserId());
        return buildLinkedChildren(context.parentId(), termCode);
    }

    public ParentDto.ChildOverview getChildOverview(AppUserPrincipal principal, long studentId, String termCode) {
        ParentContext context = requireParentContext(principal.getUserId());
        LinkedChildRecord child = requireLinkedChild(context.parentId(), studentId);
        int dayOfWeek = toScheduleDay(LocalDate.now().getDayOfWeek());

        ParentDto.LinkedChild linkedChild = toLinkedChild(child, termCode);
        return new ParentDto.ChildOverview(
                linkedChild,
                studentRepository.findGradeSummary(studentId, termCode),
                studentRepository.findAttendanceSummary(studentId, termCode),
                dayOfWeek == 8 ? List.of() : studentRepository.findTodaySchedules(studentId, dayOfWeek),
                studentRepository.findUpcomingExams(studentId, 3)
        );
    }

    public List<StudentDto.GradeItem> getChildGrades(AppUserPrincipal principal, long studentId, String termCode) {
        requireLinkedChild(requireParentContext(principal.getUserId()).parentId(), studentId);
        return studentRepository.findGrades(studentId, termCode);
    }

    public List<StudentDto.AttendanceItem> getChildAttendance(AppUserPrincipal principal, long studentId, String termCode) {
        requireLinkedChild(requireParentContext(principal.getUserId()).parentId(), studentId);
        return studentRepository.findAttendance(studentId, termCode);
    }

    public StudentDto.AttendanceSummary getChildAttendanceSummary(AppUserPrincipal principal, long studentId, String termCode) {
        requireLinkedChild(requireParentContext(principal.getUserId()).parentId(), studentId);
        return studentRepository.findAttendanceSummary(studentId, termCode);
    }

    public List<StudentDto.ScheduleItem> getChildSchedules(AppUserPrincipal principal, long studentId, String termCode) {
        requireLinkedChild(requireParentContext(principal.getUserId()).parentId(), studentId);
        return studentRepository.findSchedules(studentId, termCode);
    }

    public List<StudentDto.ExamItem> getChildExams(AppUserPrincipal principal, long studentId, String termCode) {
        requireLinkedChild(requireParentContext(principal.getUserId()).parentId(), studentId);
        return studentRepository.findExams(studentId, termCode);
    }

    public List<ParentDto.NotificationItem> getNotifications(AppUserPrincipal principal) {
        ParentContext context = requireParentContext(principal.getUserId());
        return parentRepository.findNotifications(context.userId(), context.parentId());
    }

    public void markNotificationRead(AppUserPrincipal principal, long notificationId) {
        ParentContext context = requireParentContext(principal.getUserId());
        if (!parentRepository.notificationVisibleToParent(notificationId, context.parentId())) {
            throw ApiException.notFound("Notification not found.");
        }
        studentRepository.markNotificationRead(notificationId, context.userId());
    }

    public List<ParentDto.RequestItem> getRequests(AppUserPrincipal principal) {
        ParentContext context = requireParentContext(principal.getUserId());
        return parentRepository.findRequests(context.userId()).stream()
                .map(this::toParentRequestItem)
                .toList();
    }

    public ParentDto.RequestItem getRequestById(AppUserPrincipal principal, long requestId) {
        ParentContext context = requireParentContext(principal.getUserId());
        ParentRequestRow row = parentRepository.findRequestById(context.userId(), requestId)
                .orElseThrow(() -> ApiException.notFound("Request not found."));

        return new ParentDto.RequestItem(
                row.requestId(),
                row.studentId(),
                row.studentCode(),
                row.studentName(),
                row.requestType(),
                row.title(),
                row.content(),
                row.status(),
                row.submittedAt(),
                row.lastUpdatedAt(),
                studentRepository.findRequestUpdates(row.requestId())
        );
    }

    public ParentDto.RequestItem createRequest(AppUserPrincipal principal, ParentDto.CreateRequestRequest request) {
        ParentContext context = requireParentContext(principal.getUserId());
        requireLinkedChild(context.parentId(), request.studentId());

        String requestType = request.requestType().trim().toUpperCase();
        if (!REQUEST_TYPES.contains(requestType)) {
            throw ApiException.badRequest("Unsupported request type.");
        }

        long requestId = studentRepository.createRequest(
                context.userId(),
                request.studentId(),
                requestType,
                request.title().trim(),
                request.content().trim()
        );
        studentRepository.insertRequestUpdate(requestId, context.userId(), null, "PENDING", "Parent submitted request.");
        return getRequestById(principal, requestId);
    }

    private ParentContext requireParentContext(long userId) {
        return parentRepository.findParentContextByUserId(userId)
                .orElseThrow(() -> ApiException.notFound("Parent profile not found."));
    }

    private LinkedChildRecord requireLinkedChild(long parentId, long studentId) {
        return parentRepository.findLinkedChildren(parentId).stream()
                .filter(child -> child.studentId() == studentId)
                .findFirst()
                .orElseThrow(() -> ApiException.forbidden("Student is not linked to this parent."));
    }

    private List<ParentDto.LinkedChild> buildLinkedChildren(long parentId, String termCode) {
        return parentRepository.findLinkedChildren(parentId).stream()
                .map(child -> toLinkedChild(child, termCode))
                .toList();
    }

    private ParentDto.LinkedChild toLinkedChild(LinkedChildRecord child, String termCode) {
        long absentCount = studentRepository.countAbsences(child.studentId(), termCode);
        return new ParentDto.LinkedChild(
                child.studentId(),
                child.studentCode(),
                child.fullName(),
                child.enrollmentStatus(),
                child.relationshipType(),
                child.primary(),
                studentRepository.calculateCurrentGpa(child.studentId(), termCode),
                absentCount,
                absentCount >= 1
        );
    }

    private ParentDto.ParentProfile toProfile(ParentContext context) {
        return new ParentDto.ParentProfile(
                context.parentId(),
                context.fullName(),
                context.email(),
                context.phone()
        );
    }

    private ParentDto.RequestItem toParentRequestItem(ParentRequestRow row) {
        return new ParentDto.RequestItem(
                row.requestId(),
                row.studentId(),
                row.studentCode(),
                row.studentName(),
                row.requestType(),
                row.title(),
                row.content(),
                row.status(),
                row.submittedAt(),
                row.lastUpdatedAt(),
                List.of()
        );
    }

    private int toScheduleDay(DayOfWeek dayOfWeek) {
        return dayOfWeek == DayOfWeek.SUNDAY ? 8 : dayOfWeek.getValue() + 1;
    }
}
