import { API_BASE_URL } from '@/lib/config'
import type {
  APIKeyRecord,
  Approval,
  DashboardStats,
  FixResponse,
  ScanCreatePayload,
  ScanCreateResponse,
  ScanDetail,
  ScanSummary
} from '@/lib/types'

async function handleJson<T>(response: Response): Promise<T> {
  if (!response.ok) {
    const text = await response.text()
    throw new Error(text || 'Request failed')
  }

  return response.json() as Promise<T>
}

export async function fetchDashboardData(params: { userId?: string; orgId?: string }) {
  const search = new URLSearchParams()

  if (params.orgId) search.set('org_id', params.orgId)
  else if (params.userId) search.set('user_id', params.userId)

  const query = search.toString()
  const suffix = query ? `?${query}` : ''

  const [scans, stats] = await Promise.all([
    fetch(`${API_BASE_URL}/scans${suffix}`, { cache: 'no-store' }).then(handleJson<ScanSummary[]>),
    fetch(`${API_BASE_URL}/stats${suffix}`, { cache: 'no-store' }).then(handleJson<DashboardStats>)
  ])

  return { scans, stats }
}

export async function createScan(payload: ScanCreatePayload) {
  return fetch(`${API_BASE_URL}/scans`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(payload)
  }).then(handleJson<ScanCreateResponse>)
}

export async function deleteScan(id: string) {
  await fetch(`${API_BASE_URL}/scans/${id}`, {
    method: 'DELETE'
  }).then(handleJson<{ message: string }>)
}

export async function fetchScan(id: string) {
  return fetch(`${API_BASE_URL}/scans/${id}`, { cache: 'no-store' }).then(handleJson<ScanDetail>)
}

export async function fetchScanApproval(id: string) {
  return fetch(`${API_BASE_URL}/approvals/scan/${id}`, { cache: 'no-store' }).then(handleJson<Approval>)
}

export async function fetchApprovals(params: { userId?: string; orgId?: string }) {
  const search = new URLSearchParams()

  if (params.orgId) search.set('org_id', params.orgId)
  else if (params.userId) search.set('user_id', params.userId)

  const query = search.toString()
  const suffix = query ? `?${query}` : ''

  return fetch(`${API_BASE_URL}/approvals${suffix}`, { cache: 'no-store' }).then(handleJson<Approval[]>)
}

export async function requestApproval(params: {
  scanId: string
  reason: string
  requestedBy?: string
  requestedByEmail?: string
  orgId?: string
}) {
  return fetch(`${API_BASE_URL}/approvals`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({
      scan_id: params.scanId,
      reason: params.reason,
      requested_by: params.requestedBy ?? '',
      requested_by_email: params.requestedByEmail ?? '',
      org_id: params.orgId ?? ''
    })
  }).then(handleJson<{ id?: string; message: string }>)
}

export async function reviewApproval(params: {
  approvalId: string
  decision: 'approved' | 'rejected'
  reviewerNote?: string
  reviewedBy?: string
  reviewedByEmail?: string
}) {
  return fetch(`${API_BASE_URL}/approvals/${params.approvalId}/review`, {
    method: 'PUT',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({
      decision: params.decision,
      reviewer_note: params.reviewerNote ?? '',
      reviewed_by: params.reviewedBy ?? '',
      reviewed_by_email: params.reviewedByEmail ?? ''
    })
  }).then(handleJson<{ message: string; status: string }>)
}

export async function fixScanIssues(params: {
  scanId: string
  code: string
  language: string
  issueIndex?: number
}) {
  return fetch(`${API_BASE_URL}/scans/${params.scanId}/fix`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({
      code: params.code,
      language: params.language,
      ...(typeof params.issueIndex === 'number' ? { issue_index: params.issueIndex } : {})
    })
  }).then(handleJson<FixResponse>)
}

export async function fetchApiKeys(params: { userId: string }) {
  const search = new URLSearchParams({ user_id: params.userId })
  return fetch(`${API_BASE_URL}/api-keys?${search.toString()}`, { cache: 'no-store' }).then(handleJson<APIKeyRecord[]>)
}

export async function createApiKey(params: { name: string; userId: string; orgId?: string }) {
  return fetch(`${API_BASE_URL}/api-keys`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({
      name: params.name,
      user_id: params.userId,
      org_id: params.orgId ?? ''
    })
  }).then(handleJson<APIKeyRecord>)
}

export async function revokeApiKey(keyId: string) {
  return fetch(`${API_BASE_URL}/api-keys/${keyId}`, {
    method: 'DELETE'
  }).then(handleJson<{ status: string }>)
}
