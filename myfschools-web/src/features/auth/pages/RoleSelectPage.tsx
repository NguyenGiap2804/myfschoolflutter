import { useMemo, useState } from 'react'
import { Navigate, useNavigate } from 'react-router-dom'
import { ApiError } from '../../../core/api/http'
import { useAuth } from '../../../core/auth/auth-context'
import { defaultPathForRole, getSupportedWebRoles, type WebRole } from '../../../core/auth/auth-types'

const roleLabels: Record<WebRole, { title: string; description: string }> = {
  ADMIN: {
    title: 'Admin',
    description: 'Quản trị dữ liệu số lượng lớn, xử lý đơn và quản lý thông báo qua giao diện web.',
  },
  STUDENT: {
    title: 'Student',
    description: 'Xem dashboard, điểm, lịch học, lịch thi và thông báo học vụ trên web.',
  },
}

export function RoleSelectPage() {
  const { session, chooseRole, isBootstrapping } = useAuth()
  const navigate = useNavigate()
  const [errorMessage, setErrorMessage] = useState<string | null>(null)
  const [pendingRole, setPendingRole] = useState<WebRole | null>(null)

  const roles = useMemo(() => {
    if (!session) {
      return []
    }
    return getSupportedWebRoles(session.profile.roles)
  }, [session])

  if (isBootstrapping) {
    return <div className="screen-state">Đang tải vai trò...</div>
  }

  if (!session) {
    return <Navigate to="/login" replace />
  }

  if (roles.length === 0) {
    return <Navigate to="/login" replace />
  }

  if (roles.length === 1) {
    return <Navigate to={defaultPathForRole(roles[0])} replace />
  }

  const handlePickRole = async (role: WebRole) => {
    setPendingRole(role)
    setErrorMessage(null)

    try {
      await chooseRole(role)
      navigate(defaultPathForRole(role), { replace: true })
    } catch (error) {
      if (error instanceof ApiError) {
        setErrorMessage(error.message)
      } else {
        setErrorMessage('Không thể chuyển role. Vui lòng thử lại.')
      }
    } finally {
      setPendingRole(null)
    }
  }

  return (
    <div className="auth-shell auth-shell-compact">
      <section className="auth-panel auth-panel-form auth-panel-full">
        <div>
          <p className="eyebrow">Role Selection</p>
          <h2>Chọn cổng làm việc</h2>
          <p className="muted-copy">
            Tài khoản này có nhiều role hợp lệ trên web. Chọn một role để hệ thống phát hành token đúng quyền.
          </p>
        </div>

        <div data-testid="role-grid" className="role-grid">
          {roles.map((role) => (
            <button
              key={role}
              type="button"
              data-testid={`role-option-${role.toLowerCase()}`}
              className="role-card"
              onClick={() => void handlePickRole(role)}
              disabled={pendingRole !== null}
            >
              <strong>{roleLabels[role].title}</strong>
              <span>{roleLabels[role].description}</span>
              <em>{pendingRole === role ? 'Đang chuyển...' : 'Chọn role này'}</em>
            </button>
          ))}
        </div>

        {errorMessage && <div data-testid="role-error" className="form-error">{errorMessage}</div>}
      </section>
    </div>
  )
}
