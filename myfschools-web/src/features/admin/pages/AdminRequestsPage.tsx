import { useCallback, useEffect, useState } from 'react'
import { ApiError } from '../../../core/api/http'
import { useAuth } from '../../../core/auth/auth-context'
import { fetchRequestDetail, fetchRequests, updateRequestStatus } from '../admin-api'
import type { AdminRequestItem, PageMeta } from '../admin-types'

const emptyMeta: PageMeta = { page: 1, size: 10, total: 0 }

export function AdminRequestsPage() {
  const auth = useAuth()
  const [requests, setRequests] = useState<AdminRequestItem[]>([])
  const [meta, setMeta] = useState<PageMeta>(emptyMeta)
  const [selectedRequest, setSelectedRequest] = useState<AdminRequestItem | null>(null)
  const [selectedRequestId, setSelectedRequestId] = useState<number | null>(null)
  const [status, setStatus] = useState('')
  const [requestType, setRequestType] = useState('')
  const [studentId, setStudentId] = useState('')
  const [loading, setLoading] = useState(true)
  const [error, setError] = useState<string | null>(null)
  const [comment, setComment] = useState('')

  const loadRequests = useCallback(async (page = meta.page) => {
    setLoading(true)
    setError(null)
    try {
      const result = await fetchRequests(auth, { page, size: meta.size, status, requestType, studentId })
      setRequests(result.items)
      setMeta(result.meta)
    } catch (loadError) {
      setError(loadError instanceof ApiError ? loadError.message : 'Không tải được danh sách đơn từ.')
    } finally {
      setLoading(false)
    }
  }, [auth, meta.page, meta.size, requestType, status, studentId])

  useEffect(() => {
    void loadRequests(1)
  }, [loadRequests])

  useEffect(() => {
    if (!selectedRequestId) {
      return
    }

    const loadDetail = async () => {
      try {
        const detail = await fetchRequestDetail(auth, selectedRequestId)
        setSelectedRequest(detail)
      } catch (loadError) {
        setError(loadError instanceof ApiError ? loadError.message : 'Không tải được chi tiết đơn.')
      }
    }

    void loadDetail()
  }, [auth, selectedRequestId])

  const handleSelectRequest = async (requestId: number) => {
    setSelectedRequestId(requestId)
  }

  const handleUpdateStatus = async (newStatus: string) => {
    if (!selectedRequest) {
      return
    }

    try {
      const updated = await updateRequestStatus(auth, selectedRequest.requestId, { newStatus, comment })
      setSelectedRequestId(updated.requestId)
      setSelectedRequest(updated)
      setComment('')
      await loadRequests(meta.page)
    } catch (updateError) {
      setError(updateError instanceof ApiError ? updateError.message : 'Không cập nhật được trạng thái đơn.')
    }
  }

  return (
    <section className="page-panel page-panel-split">
      <div className="panel-card">
        <div className="page-head">
          <div>
            <p className="eyebrow">Requests</p>
            <h2>Xử lý đơn từ</h2>
          </div>
          <div className="toolbar toolbar-wide">
            <select value={status} onChange={(event) => setStatus(event.target.value)}>
              <option value="">Tất cả trạng thái</option>
              <option value="PENDING">PENDING</option>
              <option value="IN_PROGRESS">IN_PROGRESS</option>
              <option value="APPROVED">APPROVED</option>
              <option value="REJECTED">REJECTED</option>
            </select>
            <select value={requestType} onChange={(event) => setRequestType(event.target.value)}>
              <option value="">Tất cả loại đơn</option>
              <option value="LEAVE">LEAVE</option>
              <option value="EXAM_DELAY">EXAM_DELAY</option>
              <option value="GRADE_REVIEW">GRADE_REVIEW</option>
              <option value="OTHER">OTHER</option>
            </select>
            <input
              value={studentId}
              onChange={(event) => setStudentId(event.target.value)}
              placeholder="Student ID"
            />
          </div>
        </div>

        {error && <div className="form-error">{error}</div>}

        {loading ? (
          <div className="table-empty">Đang tải danh sách đơn từ...</div>
        ) : (
          <>
            <div className="table-wrap">
              <table className="data-table">
                <thead>
                  <tr>
                    <th>Tiêu đề</th>
                    <th>Học sinh</th>
                    <th>Người tạo</th>
                    <th>Loại</th>
                    <th>Trạng thái</th>
                    <th>Cập nhật</th>
                  </tr>
                </thead>
                <tbody>
                  {requests.map((request) => (
                    <tr key={request.requestId} onClick={() => void handleSelectRequest(request.requestId)} className="clickable-row">
                      <td>{request.title}</td>
                      <td>
                        <div>{request.studentName}</div>
                        <div className="subtle">{request.studentCode}</div>
                      </td>
                      <td>{request.createdByName}</td>
                      <td>{request.requestType}</td>
                      <td><span className={`status-badge status-${request.status.toLowerCase()}`}>{request.status}</span></td>
                      <td>{new Date(request.lastUpdatedAt).toLocaleString('vi-VN')}</td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
            <Pagination meta={meta} onPageChange={(page) => void loadRequests(page)} />
          </>
        )}
      </div>

      <div className="panel-card">
        <p className="eyebrow">Request Detail</p>
        {selectedRequest ? (
          <div className="detail-stack">
            <h3>{selectedRequest.title}</h3>
            <div className="detail-meta">
              <span>{selectedRequest.studentName} ({selectedRequest.studentCode})</span>
              <span>{selectedRequest.requestType}</span>
              <span className={`status-badge status-${selectedRequest.status.toLowerCase()}`}>{selectedRequest.status}</span>
            </div>
            <p>{selectedRequest.content}</p>

            <label>
              Ghi chú xử lý
              <textarea value={comment} onChange={(event) => setComment(event.target.value)} rows={4} />
            </label>

            <div className="action-row">
              <button className="ghost-button" onClick={() => void handleUpdateStatus('IN_PROGRESS')}>Chuyển IN_PROGRESS</button>
              <button className="ghost-button" onClick={() => void handleUpdateStatus('APPROVED')}>Approve</button>
              <button className="ghost-button" onClick={() => void handleUpdateStatus('REJECTED')}>Reject</button>
            </div>

            <div className="timeline">
              {selectedRequest.updates.map((update) => (
                <article key={update.updateId} className="timeline-item">
                  <strong>{update.newStatus}</strong>
                  <span>{update.updatedByName} • {new Date(update.updatedAt).toLocaleString('vi-VN')}</span>
                  <p>{update.comment ?? 'Không có ghi chú.'}</p>
                </article>
              ))}
            </div>
          </div>
        ) : (
          <div className="table-empty">Chọn một đơn để xem chi tiết và cập nhật trạng thái.</div>
        )}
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
