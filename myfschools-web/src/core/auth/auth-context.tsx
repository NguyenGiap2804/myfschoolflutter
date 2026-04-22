/* eslint-disable react-refresh/only-export-components */
import {
  createContext,
  useContext,
  useEffect,
  useMemo,
  useState,
  type PropsWithChildren,
} from 'react'
import { ApiError, apiRequest, type ApiEnvelope } from '../api/http'
import * as authApi from './auth-api'
import { clearSession, loadSession, saveSession } from './auth-storage'
import type { AuthContextValue } from './auth-context.types'
import {
  type AuthSession,
  type WebRole,
  getSupportedWebRoles,
} from './auth-types'

const AuthContext = createContext<AuthContextValue | null>(null)

function updateStoredSession(session: AuthSession | null, setSession: (session: AuthSession | null) => void): void {
  setSession(session)
  if (session) {
    saveSession(session)
    return
  }
  clearSession()
}

export function AuthProvider({ children }: PropsWithChildren) {
  const [session, setSession] = useState<AuthSession | null>(null)
  const [isBootstrapping, setIsBootstrapping] = useState(true)

  useEffect(() => {
    const restore = async () => {
      const stored = loadSession()
      if (!stored) {
        setIsBootstrapping(false)
        return
      }

      try {
        const refreshed = await authApi.refresh(stored.tokens.refreshToken)
        updateStoredSession(
          {
            ...refreshed,
            requiresRoleSelection: stored.requiresRoleSelection ?? false,
          },
          setSession,
        )
      } catch {
        updateStoredSession(null, setSession)
      } finally {
        setIsBootstrapping(false)
      }
    }

    void restore()
  }, [])

  const value = useMemo<AuthContextValue>(() => {
    const authorizedRequest = async <T,>(path: string, init: RequestInit = {}): Promise<ApiEnvelope<T>> => {
      if (!session) {
        throw new ApiError(401, 'Session not found.')
      }

      try {
        return await apiRequest<T>(path, {
          ...init,
          headers: {
            ...(init.headers ?? {}),
            Authorization: `Bearer ${session.tokens.accessToken}`,
          },
        })
      } catch (error) {
        if (!(error instanceof ApiError) || error.status !== 401) {
          throw error
        }

        const refreshed = await authApi.refresh(session.tokens.refreshToken)
        updateStoredSession(refreshed, setSession)

        return apiRequest<T>(path, {
          ...init,
          headers: {
            ...(init.headers ?? {}),
            Authorization: `Bearer ${refreshed.tokens.accessToken}`,
          },
        })
      }
    }

    return {
      session,
      profile: session?.profile ?? null,
      isBootstrapping,
      async signIn(username: string, password: string) {
        const nextSession = await authApi.login({ username, password })
        const supportedRoles = getSupportedWebRoles(nextSession.profile.roles)
        const preparedSession: AuthSession = {
          ...nextSession,
          requiresRoleSelection: supportedRoles.length > 1,
        }
        updateStoredSession(preparedSession, setSession)
        return preparedSession
      },
      async chooseRole(role: WebRole) {
        if (!session) {
          throw new ApiError(401, 'Session not found.')
        }

        const nextSession = await authApi.selectRole(session.tokens.refreshToken, role)
        const preparedSession: AuthSession = {
          ...nextSession,
          requiresRoleSelection: false,
        }
        updateStoredSession(preparedSession, setSession)
        return preparedSession
      },
      async signOut() {
        const refreshToken = session?.tokens.refreshToken
        updateStoredSession(null, setSession)
        if (!refreshToken) {
          return
        }

        try {
          await authApi.logout(refreshToken)
        } catch {
          // Local session is already cleared; backend logout failure should not block UX.
        }
      },
      authorizedRequest,
      async authorizedFetch<T>(path: string, init: RequestInit = {}) {
        const response = await authorizedRequest<T>(path, init)
        return response.data
      },
    }
  }, [isBootstrapping, session])

  return <AuthContext.Provider value={value}>{children}</AuthContext.Provider>
}

export function useAuth(): AuthContextValue {
  const context = useContext(AuthContext)
  if (!context) {
    throw new Error('useAuth must be used within AuthProvider.')
  }
  return context
}
