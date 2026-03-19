#!/usr/bin/env bash
set -euo pipefail

ROOT="${1:-.}"
cd "$ROOT"

mkdir -p "app/(app)/approvals"
cat > "app/(app)/approvals/page.tsx" <<'EOF'
import { ApprovalsPageClient } from '@/components/approvals/approvals-page-client'

export default function ApprovalsPage() {
  return <ApprovalsPageClient />
}
EOF

mkdir -p "app/(app)/api-keys"
cat > "app/(app)/api-keys/page.tsx" <<'EOF'
import { ApiKeysPageClient } from '@/components/api-keys/api-keys-page-client'

export default function ApiKeysPage() {
  return <ApiKeysPageClient />
}
EOF

mkdir -p "components/approvals"
cat > "components/approvals/approvals-page-client.tsx" <<'EOF'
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
EOF

mkdir -p "components/api-keys"
cat > "components/api-keys/api-keys-page-client.tsx" <<'EOF'
'use client'

import { useMemo, useState } from 'react'
import { useOrganization, useUser } from '@clerk/nextjs'
import {
  CheckCircle2,
  Copy,
  KeyRound,
  Loader2,
  Plus,
  RefreshCcw,
  Shield,
  Terminal,
  Trash2
} from 'lucide-react'

import { Button } from '@/components/ui/button'
import { Card, CardContent, CardHeader } from '@/components/ui/card'
import { useApiKeys } from '@/hooks/use-api-keys'
import { API_BASE_URL } from '@/lib/config'
import { formatDateTime, formatRelative } from '@/lib/utils'

function Metric({
  label,
  value,
  icon: Icon
}: {
  label: string
  value: number
  icon: typeof KeyRound
}) {
  return (
    <Card>
      <CardContent className="p-5">
        <div className="flex items-start justify-between gap-3">
          <div>
            <p className="text-[11px] uppercase tracking-[0.2em] text-white/35">{label}</p>
            <p className="mt-4 text-3xl font-semibold tracking-tight text-white">{value}</p>
          </div>
          <div className="flex h-11 w-11 items-center justify-center rounded-2xl border border-white/10 bg-white/[0.03] text-white/70">
            <Icon className="h-5 w-5" />
          </div>
        </div>
      </CardContent>
    </Card>
  )
}

export function ApiKeysPageClient() {
  const { user } = useUser()
  const { organization } = useOrganization()
  const [name, setName] = useState('')

  const {
    keys,
    createdKey,
    loading,
    creating,
    deletingId,
    error,
    refresh,
    createKey,
    revokeKey
  } = useApiKeys({ userId: user?.id, orgId: organization?.id })

  const activeKeys = keys.length
  const recentlyUsed = useMemo(() => keys.filter((key) => Boolean(key.last_used_at)).length, [keys])

  const curlSnippet = useMemo(() => {
    const secret = createdKey?.key || 'vk_your_api_key'
    return `curl -X POST ${API_BASE_URL}/v1/scan \\
  -H "Content-Type: application/json" \\
  -H "X-API-Key: ${secret}" \\
  -d '{
    "name": "Support triage agent",
    "framework": "langchain",
    "model": "gpt-4.1",
    "description": "Summarizes tickets and proposes actions"
  }'`
  }, [createdKey?.key])

  const nodeSnippet = useMemo(() => {
    const secret = createdKey?.key || 'vk_your_api_key'
    return `const response = await fetch('${API_BASE_URL}/v1/scan', {
  method: 'POST',
  headers: {
    'Content-Type': 'application/json',
    'X-API-Key': '${secret}'
  },
  body: JSON.stringify({
    name: 'Support triage agent',
    framework: 'langchain',
    model: 'gpt-4.1',
    description: 'Summarizes tickets and proposes actions'
  })
})`
  }, [createdKey?.key])

  return (
    <div className="mx-auto max-w-7xl space-y-6 py-6">
      <div className="flex flex-wrap items-start justify-between gap-4">
        <div>
          <p className="text-[11px] uppercase tracking-[0.2em] text-white/35">Batch 3 redesign</p>
          <h1 className="mt-2 text-2xl font-semibold tracking-tight text-white">API keys</h1>
          <p className="mt-2 max-w-2xl text-sm leading-6 text-white/45">
            Create CI/CD credentials, monitor active keys, and keep integration setup lightweight for engineering teams.
          </p>
        </div>
        <Button variant="secondary" onClick={refresh}>
          <RefreshCcw className="h-4 w-4" />
          Refresh
        </Button>
      </div>

      <div className="grid gap-4 md:grid-cols-2 xl:grid-cols-3">
        <Metric label="Active keys" value={activeKeys} icon={KeyRound} />
        <Metric label="Used at least once" value={recentlyUsed} icon={Shield} />
        <Metric label="Workspace" value={organization ? 1 : 0} icon={CheckCircle2} />
      </div>

      <div className="grid gap-6 xl:grid-cols-[1.05fr_minmax(0,1fr)]">
        <Card>
          <CardHeader className="border-b border-white/8">
            <div>
              <p className="text-[11px] uppercase tracking-[0.2em] text-white/35">Issue a new secret</p>
              <h2 className="mt-2 text-lg font-semibold text-white">Create key</h2>
            </div>
          </CardHeader>
          <CardContent className="space-y-4 p-5">
            <div className="space-y-2">
              <label className="text-sm font-medium text-white">Label</label>
              <input
                value={name}
                onChange={(event) => setName(event.target.value)}
                placeholder="GitHub Actions · Production"
                className="h-11 w-full rounded-2xl border border-white/10 bg-panelAlt px-4 text-sm text-white outline-none"
              />
            </div>

            <div className="rounded-2xl border border-white/8 bg-panelAlt/75 px-4 py-4 text-sm text-white/55">
              Keys are scoped to the authenticated user. Your current backend accepts `org_id` during creation but lists keys by `user_id`.
            </div>

            <Button
              onClick={async () => {
                if (!name.trim()) return
                await createKey(name.trim())
                setName('')
              }}
              disabled={!name.trim() || creating}
            >
              {creating ? <Loader2 className="h-4 w-4 animate-spin" /> : <Plus className="h-4 w-4" />}
              Create API key
            </Button>

            {error ? (
              <div className="rounded-2xl border border-danger/20 bg-danger/10 px-4 py-4 text-sm text-danger">{error}</div>
            ) : null}

            {createdKey ? (
              <div className="rounded-2xl border border-success/20 bg-success/10 p-4">
                <div className="flex flex-wrap items-center justify-between gap-3">
                  <div>
                    <p className="text-sm font-medium text-success">New key created</p>
                    <p className="mt-1 text-sm text-white/60">Copy this secret now. The backend only returns the full token at creation time.</p>
                  </div>
                  <Button size="sm" variant="secondary" onClick={() => navigator.clipboard.writeText(createdKey.key)}>
                    <Copy className="h-4 w-4" />
                    Copy secret
                  </Button>
                </div>
                <pre className="mt-4 overflow-auto rounded-2xl border border-success/15 bg-background/80 px-4 py-4 font-mono text-sm text-white/85">
{createdKey.key}
                </pre>
              </div>
            ) : null}
          </CardContent>
        </Card>

        <Card>
          <CardHeader className="border-b border-white/8">
            <div>
              <p className="text-[11px] uppercase tracking-[0.2em] text-white/35">Current inventory</p>
              <h2 className="mt-2 text-lg font-semibold text-white">Active keys</h2>
            </div>
          </CardHeader>
          <CardContent className="p-0">
            {loading ? (
              <div className="flex justify-center py-12">
                <Loader2 className="h-6 w-6 animate-spin text-white/45" />
              </div>
            ) : keys.length === 0 ? (
              <div className="px-6 py-14 text-center">
                <KeyRound className="mx-auto h-10 w-10 text-white/35" />
                <h3 className="mt-4 text-lg font-semibold text-white">No active keys</h3>
                <p className="mt-2 text-sm text-white/45">Create your first key to enable CI/CD scans and external integrations.</p>
              </div>
            ) : (
              <div className="divide-y divide-white/6">
                {keys.map((key) => (
                  <div key={key.id} className="flex flex-col gap-4 px-5 py-4 md:flex-row md:items-center md:justify-between">
                    <div className="min-w-0">
                      <div className="flex flex-wrap items-center gap-2">
                        <p className="text-sm font-medium text-white">{key.name}</p>
                        <span className="rounded-full border border-white/10 bg-white/[0.03] px-2 py-0.5 font-mono text-[11px] text-white/50">
                          {key.key}
                        </span>
                      </div>
                      <div className="mt-2 flex flex-wrap items-center gap-3 text-sm text-white/40">
                        <span>Created {formatDateTime(key.created_at)}</span>
                        <span>·</span>
                        <span>{key.last_used_at ? `Last used ${formatRelative(key.last_used_at)}` : 'Never used'}</span>
                      </div>
                    </div>
                    <Button
                      size="sm"
                      variant="ghost"
                      onClick={() => revokeKey(key.id)}
                      disabled={deletingId === key.id}
                    >
                      {deletingId === key.id ? <Loader2 className="h-4 w-4 animate-spin" /> : <Trash2 className="h-4 w-4" />}
                      Revoke
                    </Button>
                  </div>
                ))}
              </div>
            )}
          </CardContent>
        </Card>
      </div>

      <div className="grid gap-6 xl:grid-cols-2">
        <Card>
          <CardHeader className="border-b border-white/8">
            <div>
              <p className="text-[11px] uppercase tracking-[0.2em] text-white/35">Quickstart</p>
              <h2 className="mt-2 text-lg font-semibold text-white">cURL example</h2>
            </div>
          </CardHeader>
          <CardContent className="space-y-4 p-5">
            <div className="flex items-center justify-between">
              <div className="flex items-center gap-2 text-sm text-white/55">
                <Terminal className="h-4 w-4" />
                Shell
              </div>
              <Button size="sm" variant="secondary" onClick={() => navigator.clipboard.writeText(curlSnippet)}>
                <Copy className="h-4 w-4" />
                Copy
              </Button>
            </div>
            <pre className="overflow-auto rounded-2xl border border-white/8 bg-background/80 px-4 py-4 font-mono text-xs leading-6 text-white/75">{curlSnippet}</pre>
          </CardContent>
        </Card>

        <Card>
          <CardHeader className="border-b border-white/8">
            <div>
              <p className="text-[11px] uppercase tracking-[0.2em] text-white/35">Quickstart</p>
              <h2 className="mt-2 text-lg font-semibold text-white">Node example</h2>
            </div>
          </CardHeader>
          <CardContent className="space-y-4 p-5">
            <div className="flex items-center justify-between">
              <div className="flex items-center gap-2 text-sm text-white/55">
                <Terminal className="h-4 w-4" />
                JavaScript
              </div>
              <Button size="sm" variant="secondary" onClick={() => navigator.clipboard.writeText(nodeSnippet)}>
                <Copy className="h-4 w-4" />
                Copy
              </Button>
            </div>
            <pre className="overflow-auto rounded-2xl border border-white/8 bg-background/80 px-4 py-4 font-mono text-xs leading-6 text-white/75">{nodeSnippet}</pre>
          </CardContent>
        </Card>
      </div>
    </div>
  )
}
EOF

mkdir -p "hooks"
cat > "hooks/use-approvals-data.ts" <<'EOF'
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
EOF

cat > "hooks/use-api-keys.ts" <<'EOF'
'use client'

import { useCallback, useEffect, useState } from 'react'

import { createApiKey, fetchApiKeys, revokeApiKey } from '@/lib/api'
import type { APIKeyRecord } from '@/lib/types'

export function useApiKeys({ userId, orgId }: { userId?: string; orgId?: string }) {
  const [keys, setKeys] = useState<APIKeyRecord[]>([])
  const [createdKey, setCreatedKey] = useState<APIKeyRecord | null>(null)
  const [loading, setLoading] = useState(true)
  const [creating, setCreating] = useState(false)
  const [deletingId, setDeletingId] = useState<string | null>(null)
  const [error, setError] = useState<string | null>(null)

  const load = useCallback(async () => {
    if (!userId) return

    setLoading(true)
    setError(null)

    try {
      const data = await fetchApiKeys({ userId })
      setKeys(data)
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Failed to load API keys')
    } finally {
      setLoading(false)
    }
  }, [userId])

  useEffect(() => {
    load()
  }, [load])

  async function handleCreate(name: string) {
    if (!userId) return

    setCreating(true)
    setError(null)

    try {
      const created = await createApiKey({ name, userId, orgId })
      setCreatedKey(created)
      await load()
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Failed to create API key')
    } finally {
      setCreating(false)
    }
  }

  async function handleRevoke(keyId: string) {
    setDeletingId(keyId)
    setError(null)

    try {
      await revokeApiKey(keyId)
      setKeys((current) => current.filter((item) => item.id !== keyId))
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Failed to revoke API key')
    } finally {
      setDeletingId(null)
    }
  }

  return {
    keys,
    createdKey,
    loading,
    creating,
    deletingId,
    error,
    refresh: load,
    createKey: handleCreate,
    revokeKey: handleRevoke
  }
}
EOF

mkdir -p "lib"
cat > "lib/api.ts" <<'EOF'
import { API_BASE_URL } from '@/lib/config'
import type {
  APIKeyRecord,
  Approval,
  DashboardStats,
  FixResponse,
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
EOF

cat > "lib/types.ts" <<'EOF'
export interface ScanSummary {
  id: string
  agent_name: string
  status: string
  risk_score: number
  risk_level: string
  recommendations: string
  created_at: string
  completed_at?: string | null
}

export interface DashboardStats {
  total_scans: number
  completed_scans: number
  avg_risk_score: number
  risk_breakdown: {
    critical: number
    high: number
    medium: number
    low: number
  }
}

export interface Issue {
  severity: string
  category: string
  message: string
  fix: string
  pack?: string
}

export interface RemediationItem {
  priority: number
  severity: string
  title: string
  what: string
  how: string
  effort: string
  score_impact: number
}

export interface SandboxAction {
  type?: string
  name?: string
  declared?: boolean
}

export interface SandboxSimulationResult {
  task?: string
  data_sensitivity?: string
  actions?: SandboxAction[]
}

export interface SandboxUndeclaredAction {
  action?: string
  task?: string
  description?: string
}

export interface SandboxResults {
  issues?: Array<Record<string, unknown>>
  sandbox_score_deduction?: number
  tasks_run?: number
  declared_action_rate?: number
  category_tested?: string
  undeclared_actions?: SandboxUndeclaredAction[]
  simulation_results?: SandboxSimulationResult[]
  summary?: {
    undeclared_count?: number
    unexpected_api_count?: number
  }
}

export interface Approval {
  id?: string
  scan_id?: string
  agent_name?: string
  status: 'none' | 'pending' | 'approved' | 'rejected' | string
  reason?: string
  requested_by?: string
  requested_by_email?: string
  reviewed_by?: string
  reviewed_by_email?: string
  reviewer_note?: string
  org_id?: string
  created_at?: string | null
  reviewed_at?: string | null
}

export interface APIKeyRecord {
  id: string
  name: string
  key: string
  created_at: string
  last_used_at?: string | null
}

export interface CodeFixDiffLine {
  type: 'added' | 'removed' | 'unchanged'
  line: number
  content: string
}

export interface FixResponse {
  original_code?: string
  fixed_code?: string | null
  fixable?: boolean
  change_summary?: string
  lines_changed?: number[]
  manifest_fix?: string
  diff?: CodeFixDiffLine[]
  issue_fixed?: Issue
  fixes_applied?: string[]
  issues_not_fixable?: string[]
  message?: string
}

export interface ScanDetail extends ScanSummary {
  issues?: Issue[]
  ai_summary?: string
  remediation_plan?: RemediationItem[]
  manifest?: Record<string, unknown>
  static_results?: {
    sandbox?: SandboxResults
    packs_applied?: string[]
    extra_rules_applied?: string[]
    custom_rules_applied?: number
    remediation_plan?: RemediationItem[]
    [key: string]: unknown
  }
  packs_applied?: string[]
  extra_rules_applied?: string[]
  custom_rules_applied?: number
}
EOF

echo "Batch 3 files written."
