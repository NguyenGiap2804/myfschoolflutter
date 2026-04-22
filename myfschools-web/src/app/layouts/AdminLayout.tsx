import { NavLink, Outlet, useNavigate } from 'react-router-dom'
import { useAuth } from '../../core/auth/auth-context'

export function AdminLayout() {
  const { profile, signOut } = useAuth()
  const navigate = useNavigate()

  const handleLogout = async () => {
    await signOut()
    navigate('/login', { replace: true })
  }

  return (
    <div className="portal-shell">
      <aside className="portal-sidebar">
        <div>
          <p className="eyebrow">MyFSchools Web</p>
          <h1>Admin Portal</h1>
        </div>

        <nav className="portal-nav">
          <NavLink to="/admin/dashboard">Dashboard</NavLink>
          <NavLink to="/admin/students">Students</NavLink>
          <NavLink to="/admin/parents">Parents</NavLink>
          <NavLink to="/admin/parent-links">Parent Links</NavLink>
          <NavLink to="/admin/requests">Requests</NavLink>
        </nav>

        <div className="portal-sidebar-footer">
          <p>{profile?.fullName}</p>
          <span>{profile?.email ?? profile?.username}</span>
          <button className="ghost-button" onClick={handleLogout}>Đăng xuất</button>
        </div>
      </aside>

      <main className="portal-content">
        <Outlet />
      </main>
    </div>
  )
}
