import { useEffect, useState } from 'react'
import { ApiError } from '../../../core/api/http'
import { useAuth } from '../../../core/auth/auth-context'
import { fetchStudentAttendance, fetchStudentAttendanceSummary } from '../student-api'
import type { StudentAttendanceItem, StudentAttendanceSummary } from '../student-types'

export function StudentAttendancePage() {
  const auth = useAuth()
  const [attendance, setAttendance] = useState<StudentAttendanceItem[]>([])
  const [summary, setSummary] = useState<StudentAttendanceSummary | null>(null)
  const [termCode, setTermCode] = useState('')
  const [draftTermCode, setDraftTermCode] = useState('')
  const [loading, setLoading] = useState(true)
  const [error, setError] = useState<string | null>(null)

  useEffect(() => {
    const loadAttendance = async () => {
      setLoading(true)
      setError(null)
      try {
        const [items, overview] = await Promise.all([
          fetchStudentAttendance(auth, termCode),
          fetchStudentAttendanceSummary(auth, termCode),
        ])
        setAttendance(items)
        setSummary(overview)
      } catch (loadError) {
        setError(loadError instanceof ApiError ? loadError.message : 'Không tải được dữ liệu chuyên cần.')
      } finally {
        setLoading(false)
      }
    }

    void loadAttendance()
  }, [auth, termCode])

  return (
    <section className="page-panel">
      <div className="page-head">
        <div>
          <p className="eyebrow">Attendance</p>
          <h2>Chuyên cần</h2>
        </div>
        <div className="toolbar">
          <input
            value={draftTermCode}
            onChange={(event) => setDraftTermCode(event.target.value)}
            placeholder="Ví dụ: 2026-SPRING"
          />
          <button className="primary-button" onClick={() => setTermCode(draftTermCode.trim())}>Lọc kỳ</button>
        </div>
      </div>

      {error && <div className="form-error">{error}</div>}

      <div className="stat-grid">
        <article className="stat-card">
          <span>Tổng buổi</span>
          <strong>{summary?.totalSessions ?? '-'}</strong>
        </article>
        <article className="stat-card">
          <span>Vắng</span>
          <strong>{summary?.absentCount ?? '-'}</strong>
        </article>
        <article className="stat-card">
          <span>Trễ</span>
          <strong>{summary?.lateCount ?? '-'}</strong>
        </article>
        <article className="stat-card">
          <span>Tỷ lệ vắng</span>
          <strong>{summary ? `${(summary.absentRate * 100).toFixed(1)}%` : '-'}</strong>
        </article>
      </div>

      {loading ? (
        <div className="table-empty">Đang tải dữ liệu chuyên cần...</div>
      ) : (
        <div className="table-wrap">
          <table className="data-table">
            <thead>
              <tr>
                <th>Ngày</th>
                <th>Môn học</th>
                <th>Slot</th>
                <th>Phòng</th>
                <th>Trạng thái</th>
                <th>Ghi chú</th>
              </tr>
            </thead>
            <tbody>
              {attendance.map((item) => (
                <tr key={item.attendanceId}>
                  <td>{item.sessionDate}</td>
                  <td>
                    <div>{item.subjectName}</div>
                    <div className="subtle">{item.subjectCode}</div>
                  </td>
                  <td>{item.slotNo}</td>
                  <td>{item.room}</td>
                  <td><span className={`status-badge status-${item.status.toLowerCase()}`}>{item.status}</span></td>
                  <td>{item.note ?? '-'}</td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      )}
    </section>
  )
}
