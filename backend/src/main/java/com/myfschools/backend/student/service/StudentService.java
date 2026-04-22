package com.myfschools.backend.student.service;

import com.myfschools.backend.common.exception.ApiException;
import com.myfschools.backend.common.security.AppUserPrincipal;
import com.myfschools.backend.student.dto.StudentDto;
import com.myfschools.backend.student.model.StudentContext;
import com.myfschools.backend.student.repository.JdbcStudentRepository;
import org.springframework.stereotype.Service;

import java.time.DayOfWeek;
import java.time.LocalDate;
import java.util.List;
import java.util.Set;

@Service
public class StudentService {
    private static final Set<String> REQUEST_TYPES = Set.of("LEAVE", "EXAM_DELAY", "GRADE_REVIEW", "OTHER");

    private final JdbcStudentRepository studentRepository;

    public StudentService(JdbcStudentRepository studentRepository) {
        this.studentRepository = studentRepository;
    }

    public StudentDto.Dashboard getDashboard(AppUserPrincipal principal, String termCode) {
        StudentContext context = requireStudentContext(principal.getUserId());
        int dayOfWeek = toScheduleDay(LocalDate.now().getDayOfWeek());

        return new StudentDto.Dashboard(
                toProfile(context),
                studentRepository.calculateCurrentGpa(context.studentId(), termCode),
                studentRepository.countAbsences(context.studentId(), termCode),
                studentRepository.countUnreadNotifications(context.userId(), context.studentId()),
                studentRepository.countPendingRequests(context.studentId()),
                dayOfWeek == 8 ? List.of() : studentRepository.findTodaySchedules(context.studentId(), dayOfWeek),
                studentRepository.findUpcomingExams(context.studentId(), 3)
        );
    }

    public StudentDto.StudentProfile getProfile(AppUserPrincipal principal) {
        return toProfile(requireStudentContext(principal.getUserId()));
    }

    public List<StudentDto.GradeItem> getGrades(AppUserPrincipal principal, String termCode) {
        StudentContext context = requireStudentContext(principal.getUserId());
        return studentRepository.findGrades(context.studentId(), termCode);
    }

    public StudentDto.GradeSummary getGradeSummary(AppUserPrincipal principal, String termCode) {
        StudentContext context = requireStudentContext(principal.getUserId());
        return studentRepository.findGradeSummary(context.studentId(), termCode);
    }

    public List<StudentDto.AttendanceItem> getAttendance(AppUserPrincipal principal, String termCode) {
        StudentContext context = requireStudentContext(principal.getUserId());
        return studentRepository.findAttendance(context.studentId(), termCode);
    }

    public StudentDto.AttendanceSummary getAttendanceSummary(AppUserPrincipal principal, String termCode) {
        StudentContext context = requireStudentContext(principal.getUserId());
        return studentRepository.findAttendanceSummary(context.studentId(), termCode);
    }

    public List<StudentDto.ScheduleItem> getSchedules(AppUserPrincipal principal, String termCode) {
        StudentContext context = requireStudentContext(principal.getUserId());
        return studentRepository.findSchedules(context.studentId(), termCode);
    }

    public List<StudentDto.ExamItem> getExams(AppUserPrincipal principal, String termCode) {
        StudentContext context = requireStudentContext(principal.getUserId());
        return studentRepository.findExams(context.studentId(), termCode);
    }

    public List<StudentDto.NotificationItem> getNotifications(AppUserPrincipal principal) {
        StudentContext context = requireStudentContext(principal.getUserId());
        return studentRepository.findNotifications(context.userId(), context.studentId());
    }

    public void markNotificationRead(AppUserPrincipal principal, long notificationId) {
        StudentContext context = requireStudentContext(principal.getUserId());
        if (!studentRepository.notificationVisibleToStudent(notificationId, context.studentId())) {
            throw ApiException.notFound("Notification not found.");
        }
        studentRepository.markNotificationRead(notificationId, context.userId());
    }

    public List<StudentDto.RequestItem> getRequests(AppUserPrincipal principal) {
        StudentContext context = requireStudentContext(principal.getUserId());
        return studentRepository.findRequests(context.studentId());
    }

    public StudentDto.RequestItem getRequestById(AppUserPrincipal principal, long requestId) {
        StudentContext context = requireStudentContext(principal.getUserId());
        StudentDto.RequestItem item = studentRepository.findRequestById(requestId, context.studentId())
                .orElseThrow(() -> ApiException.notFound("Request not found."));

        return new StudentDto.RequestItem(
                item.requestId(),
                item.requestType(),
                item.title(),
                item.content(),
                item.status(),
                item.submittedAt(),
                item.lastUpdatedAt(),
                studentRepository.findRequestUpdates(item.requestId())
        );
    }

    public StudentDto.RequestItem createRequest(AppUserPrincipal principal, StudentDto.CreateRequestRequest request) {
        StudentContext context = requireStudentContext(principal.getUserId());
        String requestType = request.requestType().trim().toUpperCase();
        if (!REQUEST_TYPES.contains(requestType)) {
            throw ApiException.badRequest("Unsupported request type.");
        }

        long requestId = studentRepository.createRequest(
                context.userId(),
                context.studentId(),
                requestType,
                request.title().trim(),
                request.content().trim()
        );
        studentRepository.insertRequestUpdate(requestId, context.userId(), null, "PENDING", "Student submitted request.");
        return getRequestById(principal, requestId);
    }

    private StudentContext requireStudentContext(long userId) {
        return studentRepository.findStudentContextByUserId(userId)
                .orElseThrow(() -> ApiException.notFound("Student profile not found."));
    }

    private StudentDto.StudentProfile toProfile(StudentContext context) {
        return new StudentDto.StudentProfile(
                context.studentId(),
                context.studentCode(),
                context.fullName(),
                context.email(),
                context.phone(),
                context.enrollmentStatus()
        );
    }

    private int toScheduleDay(DayOfWeek dayOfWeek) {
        return dayOfWeek == DayOfWeek.SUNDAY ? 8 : dayOfWeek.getValue() + 1;
    }
}
