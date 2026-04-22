import { useEffect, useState } from 'react'
import { ApiError } from '../../../core/api/http'
import { useAuth } from '../../../core/auth/auth-context'
import { fetchStudentExams } from '../student-api'
import type { StudentExamItem } from '../student-types'

export function StudentExamsPage() {
  const auth = useAuth()
  const [exams, setExams] = useState<StudentExamItem[]>([])
  const [termCode, setTermCode] = useState('')
  const [draftTermCode, setDraftTermCode] = useState('')
  const [loading, setLoading] = useState(true)
  const [error, setError] = useState<string | null>(null)

  useEffect(() => {
    const loadExams = async () => {
      setLoading(true)
      setError(null)
      try {
        setExams(await fetchStudentExams(auth, termCode))
      } catch (loadError) {
        setError(loadError instanceof ApiError ? loadError.message : 'Không tải được lịch thi.')
      } finally {
        setLoading(false)
      }
    }

    void loadExams()
  }, [auth, termCode])

  return (
    <section className="page-panel">
      <div className="page-head">
        <div>
          <p className="eyebrow">Exams</p>
          <h2>Lịch thi</h2>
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
        <div className="table-empty">Đang tải lịch thi...</div>
      ) : (
        <div className="table-wrap">
          <table className="data-table">
            <thead>
              <tr>
                <th>Môn học</th>
                <th>Loại thi</th>
                <th>Ngày thi</th>
                <th>Thời gian</th>
                <th>Phòng</th>
                <th>Ghi chú</th>
              </tr>
            </thead>
            <tbody>
              {exams.map((exam) => (
                <tr key={exam.examId}>
                  <td>
                    <div>{exam.subjectName}</div>
                    <div className="subtle">{exam.subjectCode} • {exam.classCode}</div>
                  </td>
                  <td>{exam.examType}</td>
                  <td>{exam.examDate}</td>
                  <td>{exam.startTime} - {exam.endTime}</td>
                  <td>{exam.room}</td>
                  <td>{exam.note ?? '-'}</td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      )}
    </section>
  )
}
