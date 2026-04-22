export interface PageMeta {
  page: number
  size: number
  total: number
}

export interface RequestUpdateItem {
  updateId: number
  updatedByUserId: number
  updatedByName: string
  oldStatus: string | null
  newStatus: string
  comment: string | null
  updatedAt: string
}

export interface AdminRequestItem {
  requestId: number
  studentId: number
  studentCode: string
  studentName: string
  createdByUserId: number
  createdByName: string
  requestType: string
  title: string
  content: string
  status: string
  submittedAt: string
  lastUpdatedAt: string
  updates: RequestUpdateItem[]
}

export interface AdminNotificationItem {
  notificationId: number
  title: string
  audienceType: string
  status: string
  targetStudentId: number | null
  targetStudentCode: string | null
  targetStudentName: string | null
  createdByName: string
  publishedAt: string
}

export interface AdminDashboard {
  totalStudents: number
  totalParents: number
  totalParentLinks: number
  pendingRequests: number
  publishedNotifications: number
  attendanceWarnings: number
  recentRequests: AdminRequestItem[]
  latestNotifications: AdminNotificationItem[]
}

export interface AdminStudentItem {
  studentId: number
  userId: number
  studentCode: string
  fullName: string
  email: string | null
  phone: string | null
  enrollmentStatus: string
  userStatus: string
  currentGpa: number
  absentCount: number
  parentCount: number
}

export interface AdminParentItem {
  parentId: number
  userId: number
  fullName: string
  email: string | null
  phone: string | null
  relationshipLabel: string | null
  userStatus: string
  childrenCount: number
}

export interface AdminParentLinkItem {
  linkId: number
  parentId: number
  parentName: string
  parentEmail: string | null
  studentId: number
  studentCode: string
  studentName: string
  relationshipType: string
  primary: boolean
}
