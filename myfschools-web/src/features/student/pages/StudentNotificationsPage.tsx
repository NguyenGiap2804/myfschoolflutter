import { useEffect, useState } from 'react'
import { ApiError } from '../../../core/api/http'
import { useAuth } from '../../../core/auth/auth-context'
import { fetchStudentNotifications, markStudentNotificationRead } from '../student-api'
import type { StudentNotificationItem } from '../student-types'

export function StudentNotificationsPage() {
  const auth = useAuth()
  const [notifications, setNotifications] = useState<StudentNotificationItem[]>([])
  const [error, setError] = useState<string | null>(null)

  useEffect(() => {
    let active = true

    const loadNotifications = async () => {
      try {
        const data = await fetchStudentNotifications(auth)
        if (active) {
          setNotifications(data)
        }
      } catch (loadError) {
        if (active) {
          setError(loadError instanceof ApiError ? loadError.message : 'Không tải được thông báo.')
        }
      }
    }

    void loadNotifications()

    return () => {
      active = false
    }
  }, [auth])

  const handleMarkRead = async (notificationId: number) => {
    try {
      await markStudentNotificationRead(auth, notificationId)
      setNotifications(await fetchStudentNotifications(auth))
    } catch (markError) {
      setError(markError instanceof ApiError ? markError.message : 'Không cập nhật được trạng thái thông báo.')
    }
  }

  return (
    <section className="page-panel">
      <div>
        <p className="eyebrow">Notifications</p>
        <h2>Thông báo</h2>
      </div>

      {error && <div className="form-error">{error}</div>}

      <div className="simple-list">
        {notifications.map((notification) => (
          <article key={notification.notificationId} className="simple-list-item">
            <div className="page-head">
              <div>
                <strong>{notification.title}</strong>
                <div className="subtle">{notification.audienceType} • {new Date(notification.publishedAt).toLocaleString('vi-VN')}</div>
              </div>
              {!notification.read && (
                <button className="ghost-button" onClick={() => void handleMarkRead(notification.notificationId)}>
                  Đánh dấu đã đọc
                </button>
              )}
            </div>
            <p>{notification.content}</p>
          </article>
        ))}
      </div>
    </section>
  )
}
