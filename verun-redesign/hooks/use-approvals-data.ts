'use client'

import { useCallback, useEffect, useState } from 'react'

import { fetchApprovals, reviewApproval } from '@/lib/api'
import type { Approval } from '@/lib/types'

export function useApprovalsData({ userId, orgId }: { userId?: string; orgId?: string }) {
  const [approvals, setApprovals] = useState<Approval[]>([])
  const [loading, setLoading] = useState(true)
  const [error, setError] = useState<string | null>(null)
  const [submittingId, setSubmittingId] = useState<string | null>(null)

  const load = useCallback(async () => {
    if (!userId && !orgId) return

    setLoading(true)
    setError(null)

    try {
      const data = await fetchApprovals({ userId, orgId })
      setApprovals(data)
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Failed to load approvals')
    } finally {
      setLoading(false)
    }
  }, [userId, orgId])

  useEffect(() => {
    load()
  }, [load])

  async function reviewRequest(params: {
    approvalId: string
    decision: 'approved' | 'rejected'
    reviewerNote?: string
    reviewedBy?: string
    reviewedByEmail?: string
  }) {
    setSubmittingId(params.approvalId)
    setError(null)

    try {
      await reviewApproval(params)
      await load()
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Failed to review approval')
    } finally {
      setSubmittingId(null)
    }
  }

  return {
    approvals,
    loading,
    error,
    submittingId,
    refresh: load,
    reviewRequest
  }
}
