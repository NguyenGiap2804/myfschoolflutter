import { Navigate, Outlet } from 'react-router-dom'
import { useAuth } from '../../core/auth/auth-context'
import { resolvePostLoginPath } from '../../core/auth/auth-routing'

export function PublicRoute() {
  const { session, isBootstrapping } = useAuth()

  if (isBootstrapping) {
    return <div className="screen-state">Đang kiểm tra phiên đăng nhập...</div>
  }

  if (session) {
    return <Navigate to={resolvePostLoginPath(session)} replace />
  }

  return <Outlet />
}
