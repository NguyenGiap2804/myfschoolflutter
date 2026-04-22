import type { AuthContextValue } from '../../core/auth/auth-context.types'
import type {
  StudentAttendanceItem,
  StudentAttendanceSummary,
  StudentDashboard,
  StudentExamItem,
  StudentGradeItem,
  StudentGradeSummary,
  StudentNotificationItem,
  StudentProfile,
  StudentRequestItem,
  StudentScheduleItem,
} from './student-types'

export async function fetchStudentDashboard(auth: AuthContextValue): Promise<StudentDashboard> {
  return auth.authorizedFetch<StudentDashboard>('/students/me/dashboard')
}

export async function fetchStudentProfile(auth: AuthContextValue): Promise<StudentProfile> {
  return auth.authorizedFetch<StudentProfile>('/students/me/profile')
}

export async function fetchStudentGrades(auth: AuthContextValue, termCode = ''): Promise<StudentGradeItem[]> {
  const query = termCode ? `?termCode=${encodeURIComponent(termCode)}` : ''
  return auth.authorizedFetch<StudentGradeItem[]>(`/students/me/grades${query}`)
}

export async function fetchStudentGradeSummary(auth: AuthContextValue, termCode = ''): Promise<StudentGradeSummary> {
  const query = termCode ? `?termCode=${encodeURIComponent(termCode)}` : ''
  return auth.authorizedFetch<StudentGradeSummary>(`/students/me/grade-summary${query}`)
}

export async function fetchStudentAttendance(auth: AuthContextValue, termCode = ''): Promise<StudentAttendanceItem[]> {
  const query = termCode ? `?termCode=${encodeURIComponent(termCode)}` : ''
  return auth.authorizedFetch<StudentAttendanceItem[]>(`/students/me/attendance${query}`)
}

export async function fetchStudentAttendanceSummary(auth: AuthContextValue, termCode = ''): Promise<StudentAttendanceSummary> {
  const query = termCode ? `?termCode=${encodeURIComponent(termCode)}` : ''
  return auth.authorizedFetch<StudentAttendanceSummary>(`/students/me/attendance-summary${query}`)
}

export async function fetchStudentSchedules(auth: AuthContextValue, termCode = ''): Promise<StudentScheduleItem[]> {
  const query = termCode ? `?termCode=${encodeURIComponent(termCode)}` : ''
  return auth.authorizedFetch<StudentScheduleItem[]>(`/students/me/schedules${query}`)
}

export async function fetchStudentExams(auth: AuthContextValue, termCode = ''): Promise<StudentExamItem[]> {
  const query = termCode ? `?termCode=${encodeURIComponent(termCode)}` : ''
  return auth.authorizedFetch<StudentExamItem[]>(`/students/me/exams${query}`)
}

export async function fetchStudentNotifications(auth: AuthContextValue): Promise<StudentNotificationItem[]> {
  return auth.authorizedFetch<StudentNotificationItem[]>('/students/me/notifications')
}

export async function markStudentNotificationRead(auth: AuthContextValue, notificationId: number): Promise<void> {
  await auth.authorizedRequest<null>(`/students/me/notifications/${notificationId}/read`, {
    method: 'POST',
  })
}

export async function fetchStudentRequests(auth: AuthContextValue): Promise<StudentRequestItem[]> {
  return auth.authorizedFetch<StudentRequestItem[]>('/students/me/requests')
}

export async function fetchStudentRequestDetail(auth: AuthContextValue, requestId: number): Promise<StudentRequestItem> {
  return auth.authorizedFetch<StudentRequestItem>(`/students/me/requests/${requestId}`)
}

export async function createStudentRequest(
  auth: AuthContextValue,
  payload: { requestType: string; title: string; content: string },
): Promise<StudentRequestItem> {
  return auth.authorizedFetch<StudentRequestItem>('/students/me/requests', {
    method: 'POST',
    body: JSON.stringify(payload),
    headers: { 'Content-Type': 'application/json' },
  })
}
