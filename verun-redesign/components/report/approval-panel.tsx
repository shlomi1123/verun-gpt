'use client'

import { useState } from 'react'
import { Ban, Loader2, Send, Shield, ThumbsDown, ThumbsUp } from 'lucide-react'
import { useOrganization, useUser } from '@clerk/nextjs'

import { requestApproval, reviewApproval } from '@/lib/api'
import type { Approval } from '@/lib/types'
import { Button } from '@/components/ui/button'
import { Card, CardContent } from '@/components/ui/card'

export function ApprovalPanel({
  scanId,
  blocked,
  approval,
  onApprovalChange
}: {
  scanId: string
  blocked: boolean
  approval: Approval | null
  onApprovalChange: (approval: Approval) => void
}) {
  const { user } = useUser()
  const { organization, membership } = useOrganization()
  const [approvalReason, setApprovalReason] = useState('')
  const [reviewNote, setReviewNote] = useState('')
  const [submitting, setSubmitting] = useState(false)
  const [showRequest, setShowRequest] = useState(false)
  const [showReview, setShowReview] = useState(false)

  const isAdmin = membership?.role === 'org:admin' || !organization
  const status = approval?.status || 'none'
  const pending = status === 'pending'
  const approved = status === 'approved'
  const rejected = status === 'rejected'

  if (!blocked && !approved) return null

  async function handleRequest() {
    if (!approvalReason.trim()) return
    setSubmitting(true)
    try {
      const response = await requestApproval({
        scanId,
        reason: approvalReason,
        requestedBy: user?.id,
        requestedByEmail: user?.emailAddresses[0]?.emailAddress,
        orgId: organization?.id
      })

      onApprovalChange({
        id: response.id,
        status: 'pending',
        reason: approvalReason,
        requested_by_email: user?.emailAddresses[0]?.emailAddress
      })
      setApprovalReason('')
      setShowRequest(false)
    } finally {
      setSubmitting(false)
    }
  }

  async function handleReview(decision: 'approved' | 'rejected') {
    if (!approval?.id) return
    setSubmitting(true)

    try {
      await reviewApproval({
        approvalId: approval.id,
        decision,
        reviewerNote: reviewNote,
        reviewedBy: user?.id,
        reviewedByEmail: user?.emailAddresses[0]?.emailAddress
      })

      onApprovalChange({
        ...approval,
        status: decision,
        reviewer_note: reviewNote,
        reviewed_by_email: user?.emailAddresses[0]?.emailAddress
      })
      setReviewNote('')
      setShowReview(false)
    } finally {
      setSubmitting(false)
    }
  }

  return (
    <Card className={approved ? 'border-warning/20 bg-warning/10' : 'border-danger/20 bg-danger/10'}>
      <CardContent className="space-y-4 p-5">
        <div className="flex flex-col gap-4 xl:flex-row xl:items-start xl:justify-between">
          <div className="flex items-start gap-3">
            <div className={`flex h-10 w-10 items-center justify-center rounded-2xl ${approved ? 'border border-warning/20 bg-warning/10 text-warning' : 'border border-danger/20 bg-danger/10 text-danger'}`}>
              {approved ? <Shield className="h-4 w-4" /> : <Ban className="h-4 w-4" />}
            </div>
            <div>
              <p className="text-sm font-medium text-white">
                {approved ? 'Override approved' : 'Deployment remains blocked'}
              </p>
              <p className="mt-2 max-w-3xl text-sm leading-6 text-white/55">
                {approved
                  ? `This scan has an explicit override${approval?.reviewed_by_email ? ` from ${approval.reviewed_by_email}` : ''}.`
                  : pending
                  ? 'An override request is already waiting for review.'
                  : rejected
                  ? `The latest override request was rejected${approval?.reviewer_note ? `: “${approval.reviewer_note}”` : ''}.`
                  : 'Request an override only when there is a documented reason to ship despite the current findings.'}
              </p>
            </div>
          </div>

          {!approved ? (
            <div className="flex flex-wrap gap-2 xl:justify-end">
              {!pending ? (
                <Button size="sm" variant="secondary" onClick={() => setShowRequest((value) => !value)}>
                  <Send className="h-4 w-4" />
                  Request override
                </Button>
              ) : null}
              {pending && isAdmin ? (
                <Button size="sm" onClick={() => setShowReview((value) => !value)}>
                  <Shield className="h-4 w-4" />
                  Review request
                </Button>
              ) : null}
            </div>
          ) : null}
        </div>

        {showRequest ? (
          <div className="space-y-3 border-t border-white/8 pt-4">
            <textarea
              value={approvalReason}
              onChange={(event) => setApprovalReason(event.target.value)}
              rows={3}
              placeholder="Explain why this agent should be approved despite the current findings"
              className="w-full rounded-2xl border border-white/10 bg-panelAlt px-4 py-3 text-sm text-white outline-none"
            />
            <div className="flex items-center gap-2">
              <Button size="sm" onClick={handleRequest} disabled={!approvalReason.trim() || submitting}>
                {submitting ? <Loader2 className="h-4 w-4 animate-spin" /> : <Send className="h-4 w-4" />}
                Submit request
              </Button>
              <Button size="sm" variant="ghost" onClick={() => setShowRequest(false)}>
                Cancel
              </Button>
            </div>
          </div>
        ) : null}

        {showReview && pending && isAdmin ? (
          <div className="space-y-3 border-t border-white/8 pt-4">
            {approval?.reason ? (
              <div className="rounded-2xl border border-white/8 bg-panelAlt/75 px-4 py-4 text-sm text-white/60">
                <p className="text-[11px] uppercase tracking-[0.18em] text-white/35">Developer reason</p>
                <p className="mt-2">{approval.reason}</p>
              </div>
            ) : null}
            <textarea
              value={reviewNote}
              onChange={(event) => setReviewNote(event.target.value)}
              rows={2}
              placeholder="Optional reviewer note"
              className="w-full rounded-2xl border border-white/10 bg-panelAlt px-4 py-3 text-sm text-white outline-none"
            />
            <div className="flex flex-wrap items-center gap-2">
              <Button size="sm" onClick={() => handleReview('approved')} disabled={submitting}>
                {submitting ? <Loader2 className="h-4 w-4 animate-spin" /> : <ThumbsUp className="h-4 w-4" />}
                Approve
              </Button>
              <Button size="sm" variant="danger" onClick={() => handleReview('rejected')} disabled={submitting}>
                <ThumbsDown className="h-4 w-4" />
                Reject
              </Button>
            </div>
          </div>
        ) : null}
      </CardContent>
    </Card>
  )
}
