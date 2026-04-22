import { useEffect, useState } from 'react'
import { ApiError } from '../../../core/api/http'
import { useAuth } from '../../../core/auth/auth-context'
import { fetchDashboard } from '../admin-api'
import type { AdminDashboard } from '../admin-types'

export function AdminDashboardPage() {
  const auth = useAuth()
  const { profile } = auth
  const [dashboard, setDashboard] = useState<AdminDashboard | null>(null)
  const [error, setError] = useState<string | null>(null)

  useEffect(() => {
    const loadDashboard = async () => {
      try {
        const nextDashboard = await fetchDashboard(auth)
        setDashboard(nextDashboard)
      } catch (loadError) {
        setError(loadError instanceof ApiError ? loadError.message : 'Không tải được dashboard admin.')
      }
    }

    void loadDashboard()
  }, [auth])

  return (
    <section className="page-panel">
      <p className="eyebrow">Admin Dashboard</p>
      <h2>Xin chào, {profile?.fullName}</h2>
      <p className="muted-copy">
        Dashboard này đang dùng dữ liệu thật từ backend admin. Các module quản trị bên dưới dùng cùng contract và cùng session.
      </p>

      {error && <div className="form-error">{error}</div>}

      <div className="stat-grid">
        <article className="stat-card">
          <span>Tổng học sinh</span>
          <strong>{dashboard?.totalStudents ?? '-'}</strong>
        </article>
        <article className="stat-card">
          <span>Tổng phụ huynh</span>
          <strong>{dashboard?.totalParents ?? '-'}</strong>
        </article>
        <article className="stat-card">
          <span>Liên kết phụ huynh</span>
          <strong>{dashboard?.totalParentLinks ?? '-'}</strong>
        </article>
        <article className="stat-card">
          <span>Đơn chờ xử lý</span>
          <strong>{dashboard?.pendingRequests ?? '-'}</strong>
        </article>
        <article className="stat-card">
          <span>Thông báo đang publish</span>
          <strong>{dashboard?.publishedNotifications ?? '-'}</strong>
        </article>
        <article className="stat-card">
          <span>Cảnh báo chuyên cần</span>
          <strong>{dashboard?.attendanceWarnings ?? '-'}</strong>
        </article>
      </div>

      <div className="page-panel-split">
        <div className="panel-card">
          <p className="eyebrow">Recent Requests</p>
          <div className="simple-list">
            {dashboard?.recentRequests.map((request) => (
              <article key={request.requestId} className="simple-list-item">
                <strong>{request.title}</strong>
                <span>{request.studentName} • {request.status}</span>
              </article>
            )) ?? <div className="table-empty">Chưa có dữ liệu.</div>}
          </div>
        </div>

        <div className="panel-card">
          <p className="eyebrow">Latest Notifications</p>
          <div className="simple-list">
            {dashboard?.latestNotifications.map((notification) => (
              <article key={notification.notificationId} className="simple-list-item">
                <strong>{notification.title}</strong>
                <span>{notification.audienceType} • {notification.status}</span>
              </article>
            )) ?? <div className="table-empty">Chưa có dữ liệu.</div>}
          </div>
        </div>
      </div>
    </section>
  )
}
