import { useState, type FormEvent } from 'react'
import { useLocation, useNavigate } from 'react-router-dom'
import { ApiError, apiBaseUrl } from '../../../core/api/http'
import { useAuth } from '../../../core/auth/auth-context'
import { resolvePostLoginPath } from '../../../core/auth/auth-routing'
import { defaultPathForRole, getSupportedWebRoles } from '../../../core/auth/auth-types'

export function LoginPage() {
  const { signIn, chooseRole, signOut } = useAuth()
  const navigate = useNavigate()
  const location = useLocation()
  const [username, setUsername] = useState('')
  const [password, setPassword] = useState('')
  const [errorMessage, setErrorMessage] = useState<string | null>(null)
  const [isSubmitting, setIsSubmitting] = useState(false)

  const from = typeof location.state?.from === 'string' ? location.state.from : null

  const handleSubmit = async (event: FormEvent<HTMLFormElement>) => {
    event.preventDefault()
    setErrorMessage(null)
    setIsSubmitting(true)

    try {
      const session = await signIn(username.trim(), password)
      const supportedRoles = getSupportedWebRoles(session.profile.roles)

      if (supportedRoles.length === 0) {
        await signOut()
        throw new ApiError(403, 'Tai khoan nay khong co quyen dung web portal.')
      }

      if (supportedRoles.length > 1) {
        navigate(from ?? '/role-select', { replace: true })
        return
      }

      if (supportedRoles.length === 1 && session.profile.activeRole !== supportedRoles[0]) {
        await chooseRole(supportedRoles[0])
        navigate(from ?? defaultPathForRole(supportedRoles[0]), { replace: true })
        return
      }

      navigate(from ?? resolvePostLoginPath(session), { replace: true })
    } catch (error) {
      if (error instanceof ApiError) {
        setErrorMessage(error.message)
      } else {
        setErrorMessage('Khong the dang nhap. Vui long thu lai.')
      }
    } finally {
      setIsSubmitting(false)
    }
  }

  return (
    <div className="auth-shell">
      <section className="auth-panel auth-panel-brand">
        <p className="eyebrow">MyFSchools</p>
        <h1>Web portal cho admin va hoc sinh</h1>
        <p className="support-copy">
          Cung mot tai khoan, cung mot backend, nhung duoc dieu huong dung role ngay sau dang nhap.
        </p>

        <div className="auth-highlight">
          <span>API base</span>
          <strong>{apiBaseUrl()}</strong>
        </div>
      </section>

      <section className="auth-panel auth-panel-form">
        <div>
          <h2>Dang nhap</h2>
          <p className="muted-copy">Dung tai khoan backend hien tai. Web chi ho tro `ADMIN` va `STUDENT`.</p>
        </div>

        <form className="auth-form" onSubmit={handleSubmit}>
          <label>
            Username
            <input
              data-testid="login-username"
              autoComplete="username"
              value={username}
              onChange={(event) => setUsername(event.target.value)}
              placeholder="admin01"
              required
            />
          </label>

          <label>
            Password
            <input
              data-testid="login-password"
              type="password"
              autoComplete="current-password"
              value={password}
              onChange={(event) => setPassword(event.target.value)}
              placeholder="123456"
              required
            />
          </label>

          {errorMessage && <div data-testid="login-error" className="form-error">{errorMessage}</div>}

          <button data-testid="login-submit" type="submit" className="primary-button" disabled={isSubmitting}>
            {isSubmitting ? 'Dang dang nhap...' : 'Vao web portal'}
          </button>
        </form>
      </section>
    </div>
  )
}
