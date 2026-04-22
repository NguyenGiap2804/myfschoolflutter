export interface StudentProfile {
  studentId: number
  studentCode: string
  fullName: string
  email: string | null
  phone: string | null
  enrollmentStatus: string
}

export interface StudentScheduleItem {
  scheduleId: number
  classCode: string
  subjectCode: string
  subjectName: string
  dayOfWeek: number
  slotNo: number
  startTime: string
  endTime: string
  room: string
}

export interface StudentExamItem {
  examId: number
  classCode: string
  subjectCode: string
  subjectName: string
  examType: string
  examDate: string
  startTime: string
  endTime: string
  room: string
  note: string | null
}

export interface StudentDashboard {
  profile: StudentProfile
  currentGpa: number
  absentCount: number
  unreadNotifications: number
  pendingRequests: number
  todaySchedules: StudentScheduleItem[]
  upcomingExams: StudentExamItem[]
}

export interface StudentGradeItem {
  classId: number
  classCode: string
  termCode: string
  subjectCode: string
  subjectName: string
  averageScore: number
  letterGrade: string
  gpaValue: number
  teacherRemark: string | null
}

export interface StudentGradeSummary {
  totalSubjects: number
  averageScore: number
  averageGpa: number
}

export interface StudentAttendanceItem {
  attendanceId: number
  sessionDate: string
  slotNo: number
  subjectCode: string
  subjectName: string
  room: string
  status: string
  note: string | null
}

export interface StudentAttendanceSummary {
  totalSessions: number
  presentCount: number
  absentCount: number
  lateCount: number
  excusedCount: number
  absentRate: number
}

export interface StudentNotificationItem {
  notificationId: number
  title: string
  content: string
  audienceType: string
  publishedAt: string
  read: boolean
}

export interface StudentRequestUpdateItem {
  updateId: number
  oldStatus: string | null
  newStatus: string
  comment: string | null
  updatedAt: string
}

export interface StudentRequestItem {
  requestId: number
  requestType: string
  title: string
  content: string
  status: string
  submittedAt: string
  lastUpdatedAt: string
  updates: StudentRequestUpdateItem[]
}
