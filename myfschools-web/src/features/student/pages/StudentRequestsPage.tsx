import { type FormEvent, useEffect, useState } from 'react'
import { ApiError } from '../../../core/api/http'
import { useAuth } from '../../../core/auth/auth-context'
import { createStudentRequest, fetchStudentRequestDetail, fetchStudentRequests } from '../student-api'
import type { StudentRequestItem } from '../student-types'

export function StudentRequestsPage() {
  const auth = useAuth()
  const [requests, setRequests] = useState<StudentRequestItem[]>([])
  const [selectedRequest, setSelectedRequest] = useState<StudentRequestItem | null>(null)
  const [error, setError] = useState<string | null>(null)
  const [form, setForm] = useState({
    requestType: 'LEAVE',
    title: '',
    content: '',
  })

  useEffect(() => {
    let active = true

    const loadRequests = async () => {
      try {
        const data = await fetchStudentRequests(auth)
        if (active) {
          setRequests(data)
        }
      } catch (loadError) {
        if (active) {
          setError(loadError instanceof ApiError ? loadError.message : 'Không tải được danh sách đơn.')
        }
      }
    }

    void loadRequests()

    return () => {
      active = false
    }
  }, [auth])

  const handleSelect = async (requestId: number) => {
    try {
      setSelectedRequest(await fetchStudentRequestDetail(auth, requestId))
    } catch (loadError) {
      setError(loadError instanceof ApiError ? loadError.message : 'Không tải được chi tiết đơn.')
    }
  }

  const handleCreate = async (event: FormEvent<HTMLFormElement>) => {
    event.preventDefault()
    try {
      const created = await createStudentRequest(auth, form)
      setSelectedRequest(created)
      setForm({ requestType: 'LEAVE', title: '', content: '' })
      setRequests(await fetchStudentRequests(auth))
    } catch (createError) {
      setError(createError instanceof ApiError ? createError.message : 'Không tạo được đơn mới.')
    }
  }

  return (
    <section className="page-panel page-panel-split">
      <div className="panel-card">
        <div>
          <p className="eyebrow">Requests</p>
          <h2>Đơn từ của tôi</h2>
        </div>

        {error && <div className="form-error">{error}</div>}

        <div className="simple-list">
          {requests.map((request) => (
            <article key={request.requestId} className="simple-list-item clickable-row" onClick={() => void handleSelect(request.requestId)}>
              <strong>{request.title}</strong>
              <span>{request.requestType} • {request.status} • {new Date(request.submittedAt).toLocaleString('vi-VN')}</span>
            </article>
          ))}
        </div>

        {selectedRequest && (
          <div className="timeline">
            <article className="timeline-item">
              <strong>{selectedRequest.title}</strong>
              <span>{selectedRequest.requestType} • {selectedRequest.status}</span>
              <p>{selectedRequest.content}</p>
            </article>
            {selectedRequest.updates.map((update) => (
              <article key={update.updateId} className="timeline-item">
                <strong>{update.newStatus}</strong>
                <span>{new Date(update.updatedAt).toLocaleString('vi-VN')}</span>
                <p>{update.comment ?? 'Không có ghi chú.'}</p>
              </article>
            ))}
          </div>
        )}
      </div>

      <div className="panel-card">
        <p className="eyebrow">Create Request</p>
        <h3>Tạo đơn mới</h3>
        <form className="stack-form" onSubmit={handleCreate}>
          <label>
            Loại đơn
            <select
              value={form.requestType}
              onChange={(event) => setForm((current) => ({ ...current, requestType: event.target.value }))}
            >
              <option value="LEAVE">LEAVE</option>
              <option value="EXAM_DELAY">EXAM_DELAY</option>
              <option value="GRADE_REVIEW">GRADE_REVIEW</option>
              <option value="OTHER">OTHER</option>
            </select>
          </label>
          <label>
            Tiêu đề
            <input
              value={form.title}
              onChange={(event) => setForm((current) => ({ ...current, title: event.target.value }))}
              required
            />
          </label>
          <label>
            Nội dung
            <textarea
              value={form.content}
              onChange={(event) => setForm((current) => ({ ...current, content: event.target.value }))}
              rows={5}
              required
            />
          </label>
          <button type="submit" className="primary-button">Gửi đơn</button>
        </form>
      </div>
    </section>
  )
}
