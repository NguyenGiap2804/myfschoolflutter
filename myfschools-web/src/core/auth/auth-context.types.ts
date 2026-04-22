import type { ApiEnvelope } from '../api/http'
import type { AuthSession, UserProfile, WebRole } from './auth-types'

export interface AuthContextValue {
  session: AuthSession | null
  profile: UserProfile | null
  isBootstrapping: boolean
  signIn: (username: string, password: string) => Promise<AuthSession>
  chooseRole: (role: WebRole) => Promise<AuthSession>
  signOut: () => Promise<void>
  authorizedRequest: <T>(path: string, init?: RequestInit) => Promise<ApiEnvelope<T>>
  authorizedFetch: <T>(path: string, init?: RequestInit) => Promise<T>
}
