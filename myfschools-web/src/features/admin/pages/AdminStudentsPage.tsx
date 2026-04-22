import { useCallback, useEffect, useState } from 'react'
import { ApiError } from '../../../core/api/http'
import { useAuth } from '../../../core/auth/auth-context'
import { fetchStudents, updateStudentStatus } from '../admin-api'
import type { AdminStudentItem, PageMeta } from '../admin-types'

const emptyMeta: PageMeta = { page: 1, size: 10, total: 0 }

export function AdminStudentsPage() {
  const auth = useAuth()
  const [students, setStudents] = useState<AdminStudentItem[]>([])
  const [meta, setMeta] = useState<PageMeta>(emptyMeta)
  const [keyword, setKeyword] = useState('')
  const [draftKeyword, setDraftKeyword] = useState('')
  const [status, setStatus] = useState('')
  const [loading, setLoading] = useState(true)
  const [error, setError] = useState<string | null>(null)

  const loadStudents = useCallback(async (page = meta.page) => {
    setLoading(true)
    setError(null)
    try {
      const result = await fetchStudents(auth, { page, size: meta.size, keyword, status })
      setStudents(result.items)
      setMeta(result.meta)
    } catch (loadError) {
      setError(loadError instanceof ApiError ? loadError.message : 'Không tải được danh sách học sinh.')
    } finally {
      setLoading(false)
    }
  }, [auth, keyword, meta.page, meta.size, status])

  useEffect(() => {
    void loadStudents(1)
  }, [loadStudents])

  const handleStatusChange = async (studentId: number, nextStatus: string) => {
    try {
      await updateStudentStatus(auth, studentId, nextStatus)
      await loadStudents(meta.page)
    } catch (updateError) {
      setError(updateError instanceof ApiError ? updateError.message : 'Không cập nhật được trạng thái học sinh.')
    }
  }

  return (
    <section className="page-panel">
      <div className="page-head">
        <div>
          <p className="eyebrow">Students</p>
          <h2>Quản lý học sinh</h2>
        </div>
        <div className="toolbar">
          <input
            value={draftKeyword}
            onChange={(event) => setDraftKeyword(event.target.value)}
            placeholder="Tìm theo mã, tên, email"
          />
          <select value={status} onChange={(event) => setStatus(event.target.value)}>
            <option value="">Tất cả trạng thái</option>
            <option value="ACTIVE">ACTIVE</option>
            <option value="INACTIVE">INACTIVE</option>
            <option value="LOCKED">LOCKED</option>
          </select>
          <button className="primary-button" onClick={() => setKeyword(draftKeyword.trim())}>Lọc</button>
        </div>
      </div>

      {error && <div className="form-error">{error}</div>}

      {loading ? (
        <div className="table-empty">Đang tải dữ liệu học sinh...</div>
      ) : (
        <>
          <div className="table-wrap">
            <table className="data-table">
              <thead>
                <tr>
                  <th>Mã SV</th>
                  <th>Họ tên</th>
                  <th>Liên hệ</th>
                  <th>Học vụ</th>
                  <th>GPA</th>
                  <th>Vắng</th>
                  <th>Phụ huynh</th>
                  <th>Trạng thái</th>
                </tr>
              </thead>
              <tbody>
                {students.map((student) => (
                  <tr key={student.studentId}>
                    <td>{student.studentCode}</td>
                    <td><strong>{student.fullName}</strong></td>
                    <td>
                      <div>{student.email ?? '-'}</div>
                      <div className="subtle">{student.phone ?? '-'}</div>
                    </td>
                    <td>{student.enrollmentStatus}</td>
                    <td>{student.currentGpa.toFixed(2)}</td>
                    <td>{student.absentCount}</td>
                    <td>{student.parentCount}</td>
                    <td>
                      <select
                        value={student.userStatus}
                        onChange={(event) => void handleStatusChange(student.studentId, event.target.value)}
                      >
                        <option value="ACTIVE">ACTIVE</option>
                        <option value="INACTIVE">INACTIVE</option>
                        <option value="LOCKED">LOCKED</option>
                      </select>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
          <Pagination meta={meta} onPageChange={(page) => void loadStudents(page)} />
        </>
      )}
    </section>
  )
}

function Pagination({ meta, onPageChange }: { meta: PageMeta; onPageChange: (page: number) => void }) {
  const totalPages = Math.max(1, Math.ceil(meta.total / meta.size))
  return (
    <div className="pagination">
      <button className="ghost-button" disabled={meta.page <= 1} onClick={() => onPageChange(meta.page - 1)}>
        Trang trước
      </button>
      <span>Trang {meta.page} / {totalPages} • Tổng {meta.total}</span>
      <button className="ghost-button" disabled={meta.page >= totalPages} onClick={() => onPageChange(meta.page + 1)}>
        Trang sau
      </button>
    </div>
  )
}
