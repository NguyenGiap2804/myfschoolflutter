import { Navigate, Route, Routes } from 'react-router-dom'
import { AdminLayout } from '../layouts/AdminLayout'
import { StudentLayout } from '../layouts/StudentLayout'
import { useAuth } from '../../core/auth/auth-context'
import { resolvePostLoginPath } from '../../core/auth/auth-routing'
import { LoginPage } from '../../features/auth/pages/LoginPage'
import { RoleSelectPage } from '../../features/auth/pages/RoleSelectPage'
import { AdminDashboardPage } from '../../features/admin/pages/AdminDashboardPage'
import { AdminParentLinksPage } from '../../features/admin/pages/AdminParentLinksPage'
import { AdminParentsPage } from '../../features/admin/pages/AdminParentsPage'
import { AdminRequestsPage } from '../../features/admin/pages/AdminRequestsPage'
import { AdminStudentsPage } from '../../features/admin/pages/AdminStudentsPage'
import { StudentAttendancePage } from '../../features/student/pages/StudentAttendancePage'
import { StudentDashboardPage } from '../../features/student/pages/StudentDashboardPage'
import { StudentExamsPage } from '../../features/student/pages/StudentExamsPage'
import { StudentGradesPage } from '../../features/student/pages/StudentGradesPage'
import { StudentNotificationsPage } from '../../features/student/pages/StudentNotificationsPage'
import { StudentRequestsPage } from '../../features/student/pages/StudentRequestsPage'
import { StudentSchedulesPage } from '../../features/student/pages/StudentSchedulesPage'
import { ProtectedRoute } from './ProtectedRoute'
import { PublicRoute } from './PublicRoute'

function HomeRedirect() {
  const { session, isBootstrapping } = useAuth()

  if (isBootstrapping) {
    return <div className="screen-state">Đang tải...</div>
  }

  if (!session) {
    return <Navigate to="/login" replace />
  }

  return <Navigate to={resolvePostLoginPath(session)} replace />
}

export function AppRouter() {
  return (
    <Routes>
      <Route element={<PublicRoute />}>
        <Route path="/login" element={<LoginPage />} />
      </Route>
      <Route path="/" element={<HomeRedirect />} />
      <Route path="/role-select" element={<RoleSelectPage />} />

      <Route element={<ProtectedRoute allowedRoles={['ADMIN']} />}>
        <Route element={<AdminLayout />}>
          <Route path="/admin/dashboard" element={<AdminDashboardPage />} />
          <Route path="/admin/students" element={<AdminStudentsPage />} />
          <Route path="/admin/parents" element={<AdminParentsPage />} />
          <Route path="/admin/parent-links" element={<AdminParentLinksPage />} />
          <Route path="/admin/requests" element={<AdminRequestsPage />} />
        </Route>
      </Route>

      <Route element={<ProtectedRoute allowedRoles={['STUDENT']} />}>
        <Route element={<StudentLayout />}>
          <Route path="/student/dashboard" element={<StudentDashboardPage />} />
          <Route path="/student/grades" element={<StudentGradesPage />} />
          <Route path="/student/attendance" element={<StudentAttendancePage />} />
          <Route path="/student/schedules" element={<StudentSchedulesPage />} />
          <Route path="/student/exams" element={<StudentExamsPage />} />
          <Route path="/student/notifications" element={<StudentNotificationsPage />} />
          <Route path="/student/requests" element={<StudentRequestsPage />} />
        </Route>
      </Route>

      <Route path="*" element={<Navigate to="/" replace />} />
    </Routes>
  )
}
