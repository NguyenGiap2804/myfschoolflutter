import { useEffect, useState } from 'react'
import { ApiError } from '../../../core/api/http'
import { useAuth } from '../../../core/auth/auth-context'
import { fetchStudentSchedules } from '../student-api'
import type { StudentScheduleItem } from '../student-types'

export function StudentSchedulesPage() {
  const auth = useAuth()
  const [schedules, setSchedules] = useState<StudentScheduleItem[]>([])
  const [termCode, setTermCode] = useState('')
  const [draftTermCode, setDraftTermCode] = useState('')
  const [loading, setLoading] = useState(true)
  const [error, setError] = useState<string | null>(null)

  useEffect(() => {
    const loadSchedules = async () => {
      setLoading(true)
      setError(null)
      try {
        setSchedules(await fetchStudentSchedules(auth, termCode))
      } catch (loadError) {
        setError(loadError instanceof ApiError ? loadError.message : 'Không tải được thời khóa biểu.')
      } finally {
        setLoading(false)
      }
    }

    void loadSchedules()
  }, [auth, termCode])

  return (
    <section className="page-panel">
      <div className="page-head">
        <div>
          <p className="eyebrow">Schedules</p>
          <h2>Thời khóa biểu</h2>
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

      {loading ? (
        <div className="table-empty">Đang tải thời khóa biểu...</div>
      ) : (
        <div className="table-wrap">
          <table className="data-table">
            <thead>
              <tr>
                <th>Môn học</th>
                <th>Lớp</th>
                <th>Thứ</th>
                <th>Slot</th>
                <th>Thời gian</th>
                <th>Phòng</th>
              </tr>
            </thead>
            <tbody>
              {schedules.map((schedule) => (
                <tr key={schedule.scheduleId}>
                  <td>
                    <div>{schedule.subjectName}</div>
                    <div className="subtle">{schedule.subjectCode}</div>
                  </td>
                  <td>{schedule.classCode}</td>
                  <td>{schedule.dayOfWeek}</td>
                  <td>{schedule.slotNo}</td>
                  <td>{schedule.startTime} - {schedule.endTime}</td>
                  <td>{schedule.room}</td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      )}
    </section>
  )
}
