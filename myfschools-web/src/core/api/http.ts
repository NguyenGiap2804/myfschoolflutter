export interface ApiEnvelope<T> {
  data: T
  message: string
  meta: Record<string, unknown>
  errors: string[]
}

export class ApiError extends Error {
  status: number
  errors: string[]

  constructor(status: number, message: string, errors: string[] = []) {
    super(message)
    this.status = status
    this.errors = errors
  }
}

const API_BASE_URL = (import.meta.env.VITE_API_BASE_URL as string | undefined)?.replace(/\/$/, '') ??
  'http://localhost:8080/api'

export function apiBaseUrl(): string {
  return API_BASE_URL
}

export async function apiRequest<T>(
  path: string,
  init: RequestInit = {},
): Promise<ApiEnvelope<T>> {
  const headers = new Headers(init.headers ?? {})

  if (!headers.has('Content-Type') && init.body) {
    headers.set('Content-Type', 'application/json')
  }

  const response = await fetch(`${API_BASE_URL}${path}`, {
    ...init,
    headers,
  })

  const text = await response.text()
  const payload = text ? JSON.parse(text) as ApiEnvelope<T> : null

  if (!response.ok || !payload) {
    const message = payload?.message ?? `Request failed with status ${response.status}`
    throw new ApiError(response.status, message, payload?.errors ?? [])
  }

  return payload
}
