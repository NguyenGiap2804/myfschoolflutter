import { defaultPathForRole, getSupportedWebRoles, type AuthSession, type UserProfile } from './auth-types'

export function resolvePostLoginPathForProfile(profile: UserProfile): string {
  const supportedRoles = getSupportedWebRoles(profile.roles)
  const activeRole = supportedRoles.find((role) => role === profile.activeRole)

  if (supportedRoles.length === 0) {
    return '/login'
  }

  if (activeRole) {
    return defaultPathForRole(activeRole)
  }

  if (supportedRoles.length === 1) {
    return defaultPathForRole(supportedRoles[0])
  }

  return '/role-select'
}

export function resolvePostLoginPath(session: AuthSession): string {
  if (session.requiresRoleSelection) {
    return '/role-select'
  }

  return resolvePostLoginPathForProfile(session.profile)
}
