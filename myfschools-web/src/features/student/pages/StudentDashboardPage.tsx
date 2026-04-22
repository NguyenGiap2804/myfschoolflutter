import { useEffect, useState } from 'react'
import { ApiError } from '../../../core/api/http'
import { useAuth } from '../../../core/auth/auth-context'
import { fetchStudentDashboard } from '../student-api'
import type { StudentDashboard } from '../student-types'

export function StudentDashboardPage() {
  const auth = useAuth()
  const { profile } = auth
  const [dashboard, setDashboard] = useState<StudentDashboard | null>(null)
  const [error, setError] = useState<string | null>(null)

  useEffect(() => {
    const loadDashboard = async () => {
      try {
        const data = await fetchStudentDashboard(auth)
        setDashboard(data)
      } catch (loadError) {
        setError(loadError instanceof ApiError ? loadError.message : 'Không tải được dashboard học sinh.')
      }
    }

    void loadDashboard()
  }, [auth])

  return (
    <section className="page-panel">
      <p className="eyebrow">Student Dashboard</p>
      <h2>Xin chào, {profile?.fullName}</h2>
      <p className="muted-copy">
        Dashboard học sinh đang dùng dữ liệu thật từ backend student portal.
      </p>

      {error && <div className="form-error">{error}</div>}

      <div className="stat-grid">
        <article className="stat-card">
          <span>Student code</span>
          <strong>{dashboard?.profile.studentCode ?? profile?.studentProfile?.studentCode ?? 'N/A'}</strong>
        </article>
        <article className="stat-card">
          <span>GPA hiện tại</span>
          <strong>{dashboard?.currentGpa?.toFixed(2) ?? '-'}</strong>
        </article>
        <article className="stat-card">
          <span>Số buổi vắng</span>
          <strong>{dashboard?.absentCount ?? '-'}</strong>
        </article>
        <article className="stat-card">
          <span>Thông báo chưa đọc</span>
          <strong>{dashboard?.unreadNotifications ?? '-'}</strong>
        </article>
        <article className="stat-card">
          <span>Đơn đang chờ</span>
          <strong>{dashboard?.pendingRequests ?? '-'}</strong>
        </article>
      </div>

      <div className="page-panel-split">
        <div className="panel-card">
          <p className="eyebrow">Today Schedule</p>
          <div className="simple-list">
            {dashboard?.todaySchedules.length ? dashboard.todaySchedules.map((schedule) => (
              <article key={schedule.scheduleId} className="simple-list-item">
                <strong>{schedule.subjectName}</strong>
                <span>{schedule.classCode} • Slot {schedule.slotNo} • {schedule.startTime} - {schedule.endTime} • {schedule.room}</span>
              </article>
            )) : <div className="table-empty">Không có lịch học hôm nay.</div>}
          </div>
        </div>

        <div className="panel-card">
          <p className="eyebrow">Upcoming Exams</p>
          <div className="simple-list">
            {dashboard?.upcomingExams.length ? dashboard.upcomingExams.map((exam) => (
              <article key={exam.examId} className="simple-list-item">
                <strong>{exam.subjectName}</strong>
                <span>{exam.examType} • {exam.examDate} • {exam.startTime} - {exam.endTime} • {exam.room}</span>
              </article>
            )) : <div className="table-empty">Chưa có lịch thi sắp tới.</div>}
          </div>
        </div>
      </div>
    </section>
  )
}
