import { apiRequest } from '../api/http'
import type { AuthResponse, UserProfile, WebRole } from './auth-types'

export interface LoginPayload {
  username: string
  password: string
  selectedRole?: string
}

export async function login(payload: LoginPayload): Promise<AuthResponse> {
  const response = await apiRequest<AuthResponse>('/auth/login', {
    method: 'POST',
    body: JSON.stringify(payload),
  })
  return response.data
}

export async function refresh(refreshToken: string): Promise<AuthResponse> {
  const response = await apiRequest<AuthResponse>('/auth/refresh', {
    method: 'POST',
    body: JSON.stringify({ refreshToken }),
  })
  return response.data
}

export async function selectRole(refreshToken: string, roleCode: WebRole): Promise<AuthResponse> {
  const response = await apiRequest<AuthResponse>('/auth/select-role', {
    method: 'POST',
    body: JSON.stringify({ refreshToken, roleCode }),
  })
  return response.data
}

export async function logout(refreshToken: string): Promise<void> {
  await apiRequest<null>('/auth/logout', {
    method: 'POST',
    body: JSON.stringify({ refreshToken }),
  })
}

export async function me(accessToken: string): Promise<UserProfile> {
  const response = await apiRequest<UserProfile>('/auth/me', {
    headers: {
      Authorization: `Bearer ${accessToken}`,
    },
  })
  return response.data
}
