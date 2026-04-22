import { Navigate, Outlet, useLocation } from 'react-router-dom'
import { useAuth } from '../../core/auth/auth-context'
import { defaultPathForRole, getSupportedWebRoles, type WebRole } from '../../core/auth/auth-types'
import { resolvePostLoginPathForProfile } from '../../core/auth/auth-routing'

interface ProtectedRouteProps {
  allowedRoles: WebRole[]
}

export function ProtectedRoute({ allowedRoles }: ProtectedRouteProps) {
  const { profile, isBootstrapping } = useAuth()
  const location = useLocation()

  if (isBootstrapping) {
    return <div className="screen-state">Đang khôi phục phiên đăng nhập...</div>
  }

  if (!profile) {
    return <Navigate to="/login" replace state={{ from: location.pathname }} />
  }

  const supportedRoles = getSupportedWebRoles(profile.roles)
  if (supportedRoles.length === 0) {
    return <Navigate to="/login" replace />
  }

  if (!allowedRoles.includes(profile.activeRole as WebRole)) {
    if (supportedRoles.length === 1) {
      return <Navigate to={defaultPathForRole(supportedRoles[0])} replace />
    }

    return <Navigate to={resolvePostLoginPathForProfile(profile)} replace />
  }

  return <Outlet />
}
