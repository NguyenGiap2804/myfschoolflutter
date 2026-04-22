import { type FormEvent, useCallback, useEffect, useState } from 'react'
import { ApiError } from '../../../core/api/http'
import { useAuth } from '../../../core/auth/auth-context'
import { createParentLink, deleteParentLink, fetchParentLinks } from '../admin-api'
import type { AdminParentLinkItem, PageMeta } from '../admin-types'

const emptyMeta: PageMeta = { page: 1, size: 10, total: 0 }

export function AdminParentLinksPage() {
  const auth = useAuth()
  const [links, setLinks] = useState<AdminParentLinkItem[]>([])
  const [meta, setMeta] = useState<PageMeta>(emptyMeta)
  const [keyword, setKeyword] = useState('')
  const [draftKeyword, setDraftKeyword] = useState('')
  const [loading, setLoading] = useState(true)
  const [error, setError] = useState<string | null>(null)
  const [form, setForm] = useState({
    parentId: '',
    studentId: '',
    relationshipType: 'FATHER',
    primary: false,
  })

  const loadLinks = useCallback(async (page = meta.page) => {
    setLoading(true)
    setError(null)
    try {
      const result = await fetchParentLinks(auth, { page, size: meta.size, keyword })
      setLinks(result.items)
      setMeta(result.meta)
    } catch (loadError) {
      setError(loadError instanceof ApiError ? loadError.message : 'Không tải được liên kết phụ huynh-học sinh.')
    } finally {
      setLoading(false)
    }
  }, [auth, keyword, meta.page, meta.size])

  useEffect(() => {
    void loadLinks(1)
  }, [loadLinks])

  const handleCreate = async (event: FormEvent<HTMLFormElement>) => {
    event.preventDefault()
    setError(null)
    try {
      await createParentLink(auth, {
        parentId: Number(form.parentId),
        studentId: Number(form.studentId),
        relationshipType: form.relationshipType,
        primary: form.primary,
      })
      setForm({ parentId: '', studentId: '', relationshipType: 'FATHER', primary: false })
      await loadLinks(1)
    } catch (createError) {
      setError(createError instanceof ApiError ? createError.message : 'Không tạo được liên kết mới.')
    }
  }

  const handleDelete = async (linkId: number) => {
    try {
      await deleteParentLink(auth, linkId)
      await loadLinks(meta.page)
    } catch (deleteError) {
      setError(deleteError instanceof ApiError ? deleteError.message : 'Không xóa được liên kết.')
    }
  }

  return (
    <section className="page-panel page-panel-split">
      <div className="panel-card">
        <div className="page-head">
          <div>
            <p className="eyebrow">Parent Links</p>
            <h2>Liên kết phụ huynh - học sinh</h2>
          </div>
          <div className="toolbar">
            <input
              value={draftKeyword}
              onChange={(event) => setDraftKeyword(event.target.value)}
              placeholder="Tìm theo tên hoặc mã sinh viên"
            />
            <button className="primary-button" onClick={() => setKeyword(draftKeyword.trim())}>Lọc</button>
          </div>
        </div>

        {error && <div className="form-error">{error}</div>}

        {loading ? (
          <div className="table-empty">Đang tải liên kết...</div>
        ) : (
          <>
            <div className="table-wrap">
              <table className="data-table">
                <thead>
                  <tr>
                    <th>Phụ huynh</th>
                    <th>Học sinh</th>
                    <th>Quan hệ</th>
                    <th>Chính</th>
                    <th></th>
                  </tr>
                </thead>
                <tbody>
                  {links.map((link) => (
                    <tr key={link.linkId}>
                      <td>
                        <div>{link.parentName}</div>
                        <div className="subtle">ID {link.parentId} • {link.parentEmail ?? '-'}</div>
                      </td>
                      <td>
                        <div>{link.studentName}</div>
                        <div className="subtle">{link.studentCode} • ID {link.studentId}</div>
                      </td>
                      <td>{link.relationshipType}</td>
                      <td>{link.primary ? 'Yes' : 'No'}</td>
                      <td>
                        <button className="ghost-button" onClick={() => void handleDelete(link.linkId)}>
                          Xóa
                        </button>
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
            <Pagination meta={meta} onPageChange={(page) => void loadLinks(page)} />
          </>
        )}
      </div>

      <div className="panel-card">
        <p className="eyebrow">Create Link</p>
        <h3>Tạo liên kết mới</h3>
        <form className="stack-form" onSubmit={handleCreate}>
          <label>
            Parent ID
            <input
              value={form.parentId}
              onChange={(event) => setForm((current) => ({ ...current, parentId: event.target.value }))}
              placeholder="1"
              required
            />
          </label>
          <label>
            Student ID
            <input
              value={form.studentId}
              onChange={(event) => setForm((current) => ({ ...current, studentId: event.target.value }))}
              placeholder="1"
              required
            />
          </label>
          <label>
            Relationship
            <select
              value={form.relationshipType}
              onChange={(event) => setForm((current) => ({ ...current, relationshipType: event.target.value }))}
            >
              <option value="FATHER">FATHER</option>
              <option value="MOTHER">MOTHER</option>
              <option value="GUARDIAN">GUARDIAN</option>
              <option value="OTHER">OTHER</option>
            </select>
          </label>
          <label className="inline-checkbox">
            <input
              type="checkbox"
              checked={form.primary}
              onChange={(event) => setForm((current) => ({ ...current, primary: event.target.checked }))}
            />
            Đặt làm liên kết chính
          </label>
          <button type="submit" className="primary-button">Tạo liên kết</button>
        </form>
      </div>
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
