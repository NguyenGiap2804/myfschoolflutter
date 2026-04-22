export type UserRole = 'ADMIN' | 'STUDENT' | 'PARENT'
export type WebRole = Extract<UserRole, 'ADMIN' | 'STUDENT'>

export interface TokenBundle {
  accessToken: string
  accessTokenExpiresAt: string
  refreshToken: string
  refreshTokenExpiresAt: string
}

export interface StudentProfile {
  studentId: number
  studentCode: string
}

export interface ParentProfile {
  parentId: number
}

export interface UserProfile {
  userId: number
  username: string
  fullName: string
  email: string | null
  phone: string | null
  activeRole: UserRole
  roles: UserRole[]
  studentProfile: StudentProfile | null
  parentProfile: ParentProfile | null
}

export interface AuthResponse {
  tokens: TokenBundle
  profile: UserProfile
}

export interface AuthSession {
  tokens: TokenBundle
  profile: UserProfile
  requiresRoleSelection?: boolean
}

export function isWebRole(role: string): role is WebRole {
  return role === 'ADMIN' || role === 'STUDENT'
}

export function getSupportedWebRoles(roles: string[]): WebRole[] {
  return roles.filter(isWebRole)
}

export function defaultPathForRole(role: WebRole): string {
  return role === 'ADMIN' ? '/admin/dashboard' : '/student/dashboard'
}
