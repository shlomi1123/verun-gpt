'use client'

import { useMemo, useState } from 'react'
import Link from 'next/link'
import { useOrganization, useUser } from '@clerk/nextjs'
import {
  AlertTriangle,
  CheckCircle2,
  Clock3,
  ExternalLink,
  FileWarning,
  Loader2,
  RefreshCcw,
  Shield,
  ThumbsDown,
  ThumbsUp,
  XCircle
} from 'lucide-react'

import { Button } from '@/components/ui/button'
import { Card, CardContent, CardHeader } from '@/components/ui/card'
import { StatusBadge } from '@/components/ui/status-badge'
import { useApprovalsData } from '@/hooks/use-approvals-data'
import type { Approval } from '@/lib/types'
import { formatDateTime, titleCase } from '@/lib/utils'

function Metric({
  label,
  value,
  icon: Icon,
  tone = 'text-white'
}: {
  label: string
  value: number
  icon: typeof Clock3
  tone?: string
}) {
  return (
    <Card>
      <CardContent className="p-5">
        <div className="flex items-start justify-between gap-3">
          <div>
            <p className="text-[11px] uppercase tracking-[0.2em] text-white/35">{label}</p>
            <p className={`mt-4 text-3xl font-semibold tracking-tight ${tone}`}>{value}</p>
          </div>
          <div className="flex h-11 w-11 items-center justify-center rounded-2xl border border-white/10 bg-white/[0.03] text-white/70">
            <Icon className="h-5 w-5" />
          </div>
        </div>
      </CardContent>
    </Card>
  )
}

function PendingApprovalCard({
  approval,
  isAdmin,
  isSubmitting,
  note,
  onNoteChange,
  onReview
}: {
  approval: Approval
  isAdmin: boolean
  isSubmitting: boolean
  note: string
  onNoteChange: (value: string) => void
  onReview: (decision: 'approved' | 'rejected') => void
}) {
  return (
    <Card className="border-warning/20 bg-warning/10">
      <CardContent className="space-y-4 p-5">
        <div className="flex flex-col gap-4 xl:flex-row xl:items-start xl:justify-between">
          <div className="min-w-0 space-y-3">
            <div className="flex flex-wrap items-center gap-2">
              <p className="text-base font-semibold text-white">{approval.agent_name || 'Unnamed agent'}</p>
              <span className="inline-flex items-center gap-1.5 rounded-full border border-warning/20 bg-warning/10 px-2.5 py-1 text-[11px] uppercase tracking-[0.16em] text-warning">
                <Clock3 className="h-3.5 w-3.5" />
                Pending
              </span>
            </div>
            <div className="flex flex-wrap items-center gap-3 text-sm text-white/45">
              <span>{approval.requested_by_email || 'Unknown requester'}</span>
              <span>·</span>
              <span>{formatDateTime(approval.created_at)}</span>
              {approval.org_id ? (
                <>
                  <span>·</span>
                  <span className="font-mono text-[12px] text-white/35">{approval.org_id}</span>
                </>
              ) : null}
            </div>
          </div>

          <div className="flex items-center gap-2">
            <Link
              href={`/report/${approval.scan_id}`}
              className="inline-flex h-10 items-center gap-2 rounded-xl border border-white/10 bg-panel px-4 text-sm font-medium text-white transition hover:bg-panelAlt"
            >
              Open report
              <ExternalLink className="h-4 w-4" />
            </Link>
          </div>
        </div>

        <div className="rounded-2xl border border-white/8 bg-panelAlt/75 px-4 py-4">
          <p className="text-[11px] uppercase tracking-[0.18em] text-white/35">Developer reason</p>
          <p className="mt-2 text-sm leading-6 text-white/60">{approval.reason || 'No reason submitted.'}</p>
        </div>

        {isAdmin ? (
          <div className="space-y-3 border-t border-white/8 pt-4">
            <textarea
              value={note}
              onChange={(event) => onNoteChange(event.target.value)}
              rows={2}
              placeholder="Optional reviewer note"
              className="w-full rounded-2xl border border-white/10 bg-panelAlt px-4 py-3 text-sm text-white outline-none"
            />
            <div className="flex flex-wrap items-center gap-2">
              <Button size="sm" onClick={() => onReview('approved')} disabled={isSubmitting}>
                {isSubmitting ? <Loader2 className="h-4 w-4 animate-spin" /> : <ThumbsUp className="h-4 w-4" />}
                Approve override
              </Button>
              <Button size="sm" variant="danger" onClick={() => onReview('rejected')} disabled={isSubmitting}>
                <ThumbsDown className="h-4 w-4" />
                Reject
              </Button>
            </div>
          </div>
        ) : (
          <div className="rounded-2xl border border-white/8 bg-background/70 px-4 py-3 text-sm text-white/50">
            Waiting for an admin reviewer to make a decision.
          </div>
        )}
      </CardContent>
    </Card>
  )
}

function ReviewedApprovalsTable({ approvals }: { approvals: Approval[] }) {
  if (!approvals.length) {
    return (
      <Card>
        <CardContent className="py-14 text-center">
          <CheckCircle2 className="mx-auto h-10 w-10 text-success" />
          <h3 className="mt-4 text-lg font-semibold text-white">No reviewed requests yet</h3>
          <p className="mt-2 text-sm text-white/45">Approved and rejected override decisions will appear here.</p>
        </CardContent>
      </Card>
    )
  }

  return (
    <Card>
      <CardHeader className="border-b border-white/8">
        <div>
          <p className="text-[11px] uppercase tracking-[0.2em] text-white/35">History</p>
          <h2 className="mt-2 text-lg font-semibold text-white">Reviewed decisions</h2>
        </div>
      </CardHeader>
      <CardContent className="p-0">
        <div className="overflow-x-auto">
          <table className="min-w-full border-collapse text-left">
            <thead>
              <tr className="border-b border-white/6 text-xs uppercase tracking-[0.18em] text-white/35">
                <th className="px-6 py-4 font-medium">Agent</th>
                <th className="px-6 py-4 font-medium">Outcome</th>
                <th className="px-6 py-4 font-medium">Requester</th>
                <th className="px-6 py-4 font-medium">Reviewer</th>
                <th className="px-6 py-4 font-medium">Reviewed</th>
                <th className="px-6 py-4 font-medium">Actions</th>
              </tr>
            </thead>
            <tbody>
              {approvals.map((approval) => (
                <tr key={approval.id} className="border-b border-white/6 last:border-b-0">
                  <td className="px-6 py-4 align-middle">
                    <div>
                      <p className="text-sm font-medium text-white">{approval.agent_name || 'Unnamed agent'}</p>
                      {approval.reviewer_note ? (
                        <p className="mt-1 max-w-md text-sm text-white/40">“{approval.reviewer_note}”</p>
                      ) : null}
                    </div>
                  </td>
                  <td className="px-6 py-4 align-middle">
                    <StatusBadge score={approval.status === 'approved' ? 90 : 20} level={approval.status} />
                  </td>
                  <td className="px-6 py-4 align-middle text-sm text-white/50">{approval.requested_by_email || '—'}</td>
                  <td className="px-6 py-4 align-middle text-sm text-white/50">{approval.reviewed_by_email || '—'}</td>
                  <td className="px-6 py-4 align-middle text-sm text-white/45">{formatDateTime(approval.reviewed_at)}</td>
                  <td className="px-6 py-4 align-middle">
                    <Link
                      href={`/report/${approval.scan_id}`}
                      className="inline-flex h-9 items-center gap-2 rounded-xl border border-white/10 px-3 text-sm text-white/65 transition hover:bg-white/[0.03] hover:text-white"
                    >
                      Report
                      <ExternalLink className="h-4 w-4" />
                    </Link>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </CardContent>
    </Card>
  )
}

export function ApprovalsPageClient() {
  const { user } = useUser()
  const { organization, membership } = useOrganization()
  const isAdmin = membership?.role === 'org:admin' || !organization
  const [notes, setNotes] = useState<Record<string, string>>({})

  const { approvals, loading, error, submittingId, reviewRequest, refresh } = useApprovalsData({
    userId: user?.id,
    orgId: organization?.id
  })

  const pending = useMemo(() => approvals.filter((approval) => approval.status === 'pending'), [approvals])
  const reviewed = useMemo(() => approvals.filter((approval) => approval.status !== 'pending'), [approvals])
  const approved = useMemo(() => approvals.filter((approval) => approval.status === 'approved'), [approvals])
  const rejected = useMemo(() => approvals.filter((approval) => approval.status === 'rejected'), [approvals])

  return (
    <div className="mx-auto max-w-7xl space-y-6 py-6">
      <div className="flex flex-wrap items-start justify-between gap-4">
        <div>
          <p className="text-[11px] uppercase tracking-[0.2em] text-white/35">Batch 3 redesign</p>
          <h1 className="mt-2 text-2xl font-semibold tracking-tight text-white">Approvals queue</h1>
          <p className="mt-2 max-w-2xl text-sm leading-6 text-white/45">
            Centralized override decisioning for blocked agents, with a clear pending queue and historical review trail.
          </p>
        </div>
        <Button variant="secondary" onClick={refresh}>
          <RefreshCcw className="h-4 w-4" />
          Refresh
        </Button>
      </div>

      <div className="grid gap-4 md:grid-cols-2 xl:grid-cols-4">
        <Metric label="Total requests" value={approvals.length} icon={Shield} />
        <Metric label="Pending" value={pending.length} icon={Clock3} tone="text-warning" />
        <Metric label="Approved" value={approved.length} icon={CheckCircle2} tone="text-success" />
        <Metric label="Rejected" value={rejected.length} icon={XCircle} tone="text-danger" />
      </div>

      <Card>
        <CardHeader className="border-b border-white/8">
          <div>
            <p className="text-[11px] uppercase tracking-[0.2em] text-white/35">Pending queue</p>
            <h2 className="mt-2 text-lg font-semibold text-white">Requests needing review</h2>
          </div>
          <span className="rounded-full border border-white/10 bg-white/[0.03] px-2.5 py-1 text-xs text-white/50">
            {pending.length} waiting
          </span>
        </CardHeader>
        <CardContent className="space-y-4 p-5">
          {loading ? (
            <div className="flex justify-center py-10">
              <Loader2 className="h-6 w-6 animate-spin text-white/45" />
            </div>
          ) : error ? (
            <div className="rounded-2xl border border-danger/20 bg-danger/10 px-4 py-4 text-sm text-danger">
              {error}
            </div>
          ) : pending.length === 0 ? (
            <div className="rounded-2xl border border-white/8 bg-panelAlt/70 px-6 py-14 text-center">
              <CheckCircle2 className="mx-auto h-10 w-10 text-success" />
              <h3 className="mt-4 text-lg font-semibold text-white">No pending approvals</h3>
              <p className="mt-2 text-sm text-white/45">Everything in the queue has already been processed.</p>
            </div>
          ) : (
            pending.map((approval) => (
              <PendingApprovalCard
                key={approval.id}
                approval={approval}
                isAdmin={isAdmin}
                isSubmitting={submittingId === approval.id}
                note={notes[approval.id || ''] || ''}
                onNoteChange={(value) => setNotes((current) => ({ ...current, [approval.id || '']: value }))}
                onReview={(decision) =>
                  reviewRequest({
                    approvalId: approval.id || '',
                    decision,
                    reviewerNote: notes[approval.id || ''] || '',
                    reviewedBy: user?.id,
                    reviewedByEmail: user?.emailAddresses[0]?.emailAddress
                  })
                }
              />
            ))
          )}
        </CardContent>
      </Card>

      <ReviewedApprovalsTable approvals={reviewed} />

      <Card>
        <CardContent className="flex flex-col gap-3 p-5 md:flex-row md:items-start md:justify-between">
          <div className="flex items-start gap-3">
            <div className="flex h-10 w-10 items-center justify-center rounded-2xl border border-white/10 bg-white/[0.03] text-white/65">
              <AlertTriangle className="h-4 w-4" />
            </div>
            <div>
              <p className="text-sm font-medium text-white">Backend note</p>
              <p className="mt-2 max-w-3xl text-sm leading-6 text-white/45">
                This screen assumes the existing backend routes already present in your FastAPI app: list approvals, review a request, and fetch the matching report by scan id.
              </p>
            </div>
          </div>
          <span className="rounded-full border border-white/10 bg-white/[0.03] px-2.5 py-1 text-xs text-white/45">
            {titleCase(organization?.name || 'Personal workspace')}
          </span>
        </CardContent>
      </Card>
    </div>
  )
}
