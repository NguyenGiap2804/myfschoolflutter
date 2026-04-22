import { NavLink, Outlet, useNavigate } from 'react-router-dom'
import { useAuth } from '../../core/auth/auth-context'

export function StudentLayout() {
  const { profile, signOut } = useAuth()
  const navigate = useNavigate()

  const handleLogout = async () => {
    await signOut()
    navigate('/login', { replace: true })
  }

  return (
    <div className="portal-shell portal-shell-student">
      <aside className="portal-sidebar">
        <div>
          <p className="eyebrow">MyFSchools Web</p>
          <h1>Student Portal</h1>
        </div>

        <nav className="portal-nav">
          <NavLink to="/student/dashboard">Dashboard</NavLink>
          <NavLink to="/student/grades">Grades</NavLink>
          <NavLink to="/student/attendance">Attendance</NavLink>
          <NavLink to="/student/schedules">Schedules</NavLink>
          <NavLink to="/student/exams">Exams</NavLink>
          <NavLink to="/student/notifications">Notifications</NavLink>
          <NavLink to="/student/requests">Requests</NavLink>
        </nav>

        <div className="portal-sidebar-footer">
          <p>{profile?.fullName}</p>
          <span>{profile?.studentProfile?.studentCode ?? profile?.username}</span>
          <button className="ghost-button" onClick={handleLogout}>Đăng xuất</button>
        </div>
      </aside>

      <main className="portal-content">
        <Outlet />
      </main>
    </div>
  )
}
