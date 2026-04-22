import type { AuthContextValue } from '../../core/auth/auth-context.types'
import type {
  AdminDashboard,
  AdminParentItem,
  AdminParentLinkItem,
  AdminRequestItem,
  AdminStudentItem,
  PageMeta,
} from './admin-types'

async function getPage<T>(
  auth: AuthContextValue,
  path: string,
): Promise<{ items: T[]; meta: PageMeta }> {
  const response = await auth.authorizedRequest<T[]>(path)
  return {
    items: response.data,
    meta: {
      page: Number(response.meta.page ?? 1),
      size: Number(response.meta.size ?? response.data.length),
      total: Number(response.meta.total ?? response.data.length),
    },
  }
}

export async function fetchDashboard(auth: AuthContextValue): Promise<AdminDashboard> {
  return auth.authorizedFetch<AdminDashboard>('/admin/dashboard')
}

export async function fetchStudents(
  auth: AuthContextValue,
  params: { page: number; size: number; keyword: string; status: string },
): Promise<{ items: AdminStudentItem[]; meta: PageMeta }> {
  const query = new URLSearchParams({
    page: String(params.page),
    size: String(params.size),
  })

  if (params.keyword) query.set('keyword', params.keyword)
  if (params.status) query.set('status', params.status)

  return getPage<AdminStudentItem>(auth, `/admin/students?${query.toString()}`)
}

export async function updateStudentStatus(auth: AuthContextValue, studentId: number, status: string): Promise<void> {
  await auth.authorizedRequest<null>(`/admin/students/${studentId}/status`, {
    method: 'PATCH',
    body: JSON.stringify({ status }),
    headers: { 'Content-Type': 'application/json' },
  })
}

export async function fetchParents(
  auth: AuthContextValue,
  params: { page: number; size: number; keyword: string; status: string },
): Promise<{ items: AdminParentItem[]; meta: PageMeta }> {
  const query = new URLSearchParams({
    page: String(params.page),
    size: String(params.size),
  })

  if (params.keyword) query.set('keyword', params.keyword)
  if (params.status) query.set('status', params.status)

  return getPage<AdminParentItem>(auth, `/admin/parents?${query.toString()}`)
}

export async function updateParentStatus(auth: AuthContextValue, parentId: number, status: string): Promise<void> {
  await auth.authorizedRequest<null>(`/admin/parents/${parentId}/status`, {
    method: 'PATCH',
    body: JSON.stringify({ status }),
    headers: { 'Content-Type': 'application/json' },
  })
}

export async function fetchParentLinks(
  auth: AuthContextValue,
  params: { page: number; size: number; keyword: string },
): Promise<{ items: AdminParentLinkItem[]; meta: PageMeta }> {
  const query = new URLSearchParams({
    page: String(params.page),
    size: String(params.size),
  })

  if (params.keyword) query.set('keyword', params.keyword)

  return getPage<AdminParentLinkItem>(auth, `/admin/parent-links?${query.toString()}`)
}

export async function createParentLink(
  auth: AuthContextValue,
  payload: { parentId: number; studentId: number; relationshipType: string; primary: boolean },
): Promise<AdminParentLinkItem> {
  return auth.authorizedFetch<AdminParentLinkItem>('/admin/parent-links', {
    method: 'POST',
    body: JSON.stringify(payload),
    headers: { 'Content-Type': 'application/json' },
  })
}

export async function deleteParentLink(auth: AuthContextValue, linkId: number): Promise<void> {
  await auth.authorizedRequest<null>(`/admin/parent-links/${linkId}`, { method: 'DELETE' })
}

export async function fetchRequests(
  auth: AuthContextValue,
  params: { page: number; size: number; status: string; requestType: string; studentId: string },
): Promise<{ items: AdminRequestItem[]; meta: PageMeta }> {
  const query = new URLSearchParams({
    page: String(params.page),
    size: String(params.size),
  })

  if (params.status) query.set('status', params.status)
  if (params.requestType) query.set('requestType', params.requestType)
  if (params.studentId) query.set('studentId', params.studentId)

  return getPage<AdminRequestItem>(auth, `/admin/requests?${query.toString()}`)
}

export async function fetchRequestDetail(auth: AuthContextValue, requestId: number): Promise<AdminRequestItem> {
  return auth.authorizedFetch<AdminRequestItem>(`/admin/requests/${requestId}`)
}

export async function updateRequestStatus(
  auth: AuthContextValue,
  requestId: number,
  payload: { newStatus: string; comment: string },
): Promise<AdminRequestItem> {
  return auth.authorizedFetch<AdminRequestItem>(`/admin/requests/${requestId}/updates`, {
    method: 'POST',
    body: JSON.stringify(payload),
    headers: { 'Content-Type': 'application/json' },
  })
}
