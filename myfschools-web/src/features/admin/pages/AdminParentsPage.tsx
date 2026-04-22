import { useCallback, useEffect, useState } from 'react'
import { ApiError } from '../../../core/api/http'
import { useAuth } from '../../../core/auth/auth-context'
import { fetchParents, updateParentStatus } from '../admin-api'
import type { AdminParentItem, PageMeta } from '../admin-types'

const emptyMeta: PageMeta = { page: 1, size: 10, total: 0 }

export function AdminParentsPage() {
  const auth = useAuth()
  const [parents, setParents] = useState<AdminParentItem[]>([])
  const [meta, setMeta] = useState<PageMeta>(emptyMeta)
  const [keyword, setKeyword] = useState('')
  const [draftKeyword, setDraftKeyword] = useState('')
  const [status, setStatus] = useState('')
  const [loading, setLoading] = useState(true)
  const [error, setError] = useState<string | null>(null)

  const loadParents = useCallback(async (page = meta.page) => {
    setLoading(true)
    setError(null)
    try {
      const result = await fetchParents(auth, { page, size: meta.size, keyword, status })
      setParents(result.items)
      setMeta(result.meta)
    } catch (loadError) {
      setError(loadError instanceof ApiError ? loadError.message : 'Không tải được danh sách phụ huynh.')
    } finally {
      setLoading(false)
    }
  }, [auth, keyword, meta.page, meta.size, status])

  useEffect(() => {
    void loadParents(1)
  }, [loadParents])

  const handleStatusChange = async (parentId: number, nextStatus: string) => {
    try {
      await updateParentStatus(auth, parentId, nextStatus)
      await loadParents(meta.page)
    } catch (updateError) {
      setError(updateError instanceof ApiError ? updateError.message : 'Không cập nhật được trạng thái phụ huynh.')
    }
  }

  return (
    <section className="page-panel">
      <div className="page-head">
        <div>
          <p className="eyebrow">Parents</p>
          <h2>Quản lý phụ huynh</h2>
        </div>
        <div className="toolbar">
          <input
            value={draftKeyword}
            onChange={(event) => setDraftKeyword(event.target.value)}
            placeholder="Tìm theo tên, email, số điện thoại"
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
        <div className="table-empty">Đang tải dữ liệu phụ huynh...</div>
      ) : (
        <>
          <div className="table-wrap">
            <table className="data-table">
              <thead>
                <tr>
                  <th>Họ tên</th>
                  <th>Liên hệ</th>
                  <th>Vai trò</th>
                  <th>Số con</th>
                  <th>Trạng thái</th>
                </tr>
              </thead>
              <tbody>
                {parents.map((parent) => (
                  <tr key={parent.parentId}>
                    <td>{parent.fullName}</td>
                    <td>
                      <div>{parent.email ?? '-'}</div>
                      <div className="subtle">{parent.phone ?? '-'}</div>
                    </td>
                    <td>{parent.relationshipLabel ?? '-'}</td>
                    <td>{parent.childrenCount}</td>
                    <td>
                      <select
                        value={parent.userStatus}
                        onChange={(event) => void handleStatusChange(parent.parentId, event.target.value)}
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
          <Pagination meta={meta} onPageChange={(page) => void loadParents(page)} />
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
