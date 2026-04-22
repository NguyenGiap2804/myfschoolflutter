import { useEffect, useState } from 'react'
import { ApiError } from '../../../core/api/http'
import { useAuth } from '../../../core/auth/auth-context'
import { fetchStudentGrades, fetchStudentGradeSummary } from '../student-api'
import type { StudentGradeItem, StudentGradeSummary } from '../student-types'

export function StudentGradesPage() {
  const auth = useAuth()
  const [grades, setGrades] = useState<StudentGradeItem[]>([])
  const [summary, setSummary] = useState<StudentGradeSummary | null>(null)
  const [termCode, setTermCode] = useState('')
  const [draftTermCode, setDraftTermCode] = useState('')
  const [loading, setLoading] = useState(true)
  const [error, setError] = useState<string | null>(null)

  useEffect(() => {
    const loadGrades = async () => {
      setLoading(true)
      setError(null)
      try {
        const [gradeData, summaryData] = await Promise.all([
          fetchStudentGrades(auth, termCode),
          fetchStudentGradeSummary(auth, termCode),
        ])
        setGrades(gradeData)
        setSummary(summaryData)
      } catch (loadError) {
        setError(loadError instanceof ApiError ? loadError.message : 'Không tải được bảng điểm.')
      } finally {
        setLoading(false)
      }
    }

    void loadGrades()
  }, [auth, termCode])

  return (
    <section className="page-panel">
      <div className="page-head">
        <div>
          <p className="eyebrow">Grades</p>
          <h2>Bảng điểm</h2>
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
          <span>Tổng môn</span>
          <strong>{summary?.totalSubjects ?? '-'}</strong>
        </article>
        <article className="stat-card">
          <span>Điểm trung bình</span>
          <strong>{summary?.averageScore?.toFixed(2) ?? '-'}</strong>
        </article>
        <article className="stat-card">
          <span>GPA trung bình</span>
          <strong>{summary?.averageGpa?.toFixed(2) ?? '-'}</strong>
        </article>
      </div>

      {loading ? (
        <div className="table-empty">Đang tải bảng điểm...</div>
      ) : (
        <div className="table-wrap">
          <table className="data-table">
            <thead>
              <tr>
                <th>Môn học</th>
                <th>Lớp</th>
                <th>Kỳ</th>
                <th>Điểm TB</th>
                <th>Letter</th>
                <th>GPA</th>
                <th>Ghi chú</th>
              </tr>
            </thead>
            <tbody>
              {grades.map((grade) => (
                <tr key={`${grade.classId}-${grade.subjectCode}`}>
                  <td>
                    <div>{grade.subjectName}</div>
                    <div className="subtle">{grade.subjectCode}</div>
                  </td>
                  <td>{grade.classCode}</td>
                  <td>{grade.termCode}</td>
                  <td>{grade.averageScore.toFixed(2)}</td>
                  <td>{grade.letterGrade}</td>
                  <td>{grade.gpaValue.toFixed(2)}</td>
                  <td>{grade.teacherRemark ?? '-'}</td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      )}
    </section>
  )
}
