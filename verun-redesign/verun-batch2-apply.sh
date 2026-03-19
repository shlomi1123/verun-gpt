#!/usr/bin/env bash
set -euo pipefail

ROOT="${1:-.}"
cd "$ROOT"

mkdir -p "app/(app)/report/[id]"
cat > "app/(app)/report/[id]/page.tsx" <<'EOF'
import { ReportPageClient } from '@/components/report/report-page-client'

export default async function ReportPage({ params }: { params: Promise<{ id: string }> }) {
  const { id } = await params
  return <ReportPageClient reportId={id} />
}
EOF

mkdir -p "components/report"
cat > "components/report/approval-panel.tsx" <<'EOF'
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
EOF

cat > "components/report/code-fixer-modal.tsx" <<'EOF'
'use client'

import { useMemo, useState } from 'react'
import { Copy, Loader2, Wand2, X } from 'lucide-react'

import { fixScanIssues } from '@/lib/api'
import type { FixResponse, Issue } from '@/lib/types'
import { Button } from '@/components/ui/button'
import { Card, CardContent, CardHeader } from '@/components/ui/card'

function DiffLine({ line }: { line: NonNullable<FixResponse['diff']>[number] }) {
  if (line.type === 'added') {
    return (
      <div className="flex gap-3 bg-success/10 px-3 py-1.5 text-xs">
        <span className="w-8 flex-shrink-0 text-right text-success">+</span>
        <span className="min-w-0 text-success">{line.content}</span>
      </div>
    )
  }

  if (line.type === 'removed') {
    return (
      <div className="flex gap-3 bg-danger/10 px-3 py-1.5 text-xs">
        <span className="w-8 flex-shrink-0 text-right text-danger">-</span>
        <span className="min-w-0 text-danger">{line.content}</span>
      </div>
    )
  }

  return (
    <div className="flex gap-3 px-3 py-1.5 text-xs text-white/35">
      <span className="w-8 flex-shrink-0 text-right">{line.line}</span>
      <span className="min-w-0">{line.content}</span>
    </div>
  )
}

export function CodeFixerModal({
  scanId,
  issue,
  issueIndex,
  issues,
  fixAll,
  onClose
}: {
  scanId: string
  issue?: Issue
  issueIndex?: number
  issues: Issue[]
  fixAll: boolean
  onClose: () => void
}) {
  const [code, setCode] = useState('')
  const [language, setLanguage] = useState('python')
  const [loading, setLoading] = useState(false)
  const [result, setResult] = useState<FixResponse | null>(null)
  const [showOnlyChanges, setShowOnlyChanges] = useState(true)

  const title = fixAll ? 'Fix all findings' : `Fix issue ${typeof issueIndex === 'number' ? issueIndex + 1 : ''}`
  const description = fixAll
    ? `Paste the relevant code below and Verun will attempt a best-effort fix for ${issues.length} findings.`
    : issue?.message || 'Paste the relevant code block to generate a targeted fix.'

  const diff = useMemo(() => {
    const lines = result?.diff || []
    if (!showOnlyChanges) return lines
    return lines.filter((line) => line.type !== 'unchanged')
  }, [result?.diff, showOnlyChanges])

  async function runFix() {
    if (!code.trim()) return
    setLoading(true)

    try {
      const response = await fixScanIssues({
        scanId,
        code,
        language,
        ...(fixAll ? {} : typeof issueIndex === 'number' ? { issueIndex } : {})
      })
      setResult(response)
    } finally {
      setLoading(false)
    }
  }

  return (
    <div className="fixed inset-0 z-50 bg-black/70 backdrop-blur-sm">
      <div className="mx-auto flex min-h-screen max-w-6xl items-center justify-center p-4">
        <Card className="max-h-[90vh] w-full overflow-hidden">
          <CardHeader className="border-b border-white/8">
            <div>
              <p className="text-[11px] uppercase tracking-[0.2em] text-white/35">Code fixer</p>
              <h3 className="mt-2 text-xl font-semibold text-white">{title}</h3>
              <p className="mt-2 max-w-3xl text-sm text-white/50">{description}</p>
            </div>
            <Button size="sm" variant="ghost" className="h-9 w-9 rounded-lg p-0" onClick={onClose}>
              <X className="h-4 w-4" />
            </Button>
          </CardHeader>
          <CardContent className="grid max-h-[calc(90vh-88px)] gap-0 overflow-hidden p-0 xl:grid-cols-[1fr_1fr]">
            <div className="border-b border-white/8 p-5 xl:border-b-0 xl:border-r">
              <div className="mb-4 flex flex-wrap items-center gap-3">
                <select
                  value={language}
                  onChange={(event) => setLanguage(event.target.value)}
                  className="h-10 rounded-xl border border-white/10 bg-panelAlt px-3 text-sm text-white outline-none"
                >
                  <option value="python">Python</option>
                  <option value="typescript">TypeScript</option>
                  <option value="javascript">JavaScript</option>
                  <option value="go">Go</option>
                </select>
                <Button onClick={runFix} disabled={loading || !code.trim()}>
                  {loading ? <Loader2 className="h-4 w-4 animate-spin" /> : <Wand2 className="h-4 w-4" />}
                  Generate fix
                </Button>
              </div>
              <textarea
                value={code}
                onChange={(event) => setCode(event.target.value)}
                placeholder="Paste the relevant code here"
                className="h-[28rem] w-full rounded-2xl border border-white/10 bg-panelAlt px-4 py-4 font-mono text-sm text-white outline-none"
              />
            </div>

            <div className="flex min-h-0 flex-col p-5">
              <div className="mb-4 flex flex-wrap items-center justify-between gap-3">
                <div>
                  <p className="text-sm font-medium text-white">Generated result</p>
                  <p className="mt-1 text-sm text-white/45">Review the diff before applying it to your codebase.</p>
                </div>
                {result?.fixed_code ? (
                  <div className="flex items-center gap-2">
                    <label className="inline-flex items-center gap-2 text-xs text-white/45">
                      <input
                        type="checkbox"
                        checked={showOnlyChanges}
                        onChange={(event) => setShowOnlyChanges(event.target.checked)}
                        className="rounded border-white/15 bg-panelAlt"
                      />
                      Show only changes
                    </label>
                    <Button size="sm" variant="secondary" onClick={() => navigator.clipboard.writeText(result.fixed_code || '')}>
                      <Copy className="h-4 w-4" />
                      Copy code
                    </Button>
                  </div>
                ) : null}
              </div>

              {!result ? (
                <div className="flex flex-1 items-center justify-center rounded-2xl border border-dashed border-white/10 bg-panelAlt/60 text-sm text-white/40">
                  Run the fixer to generate a patch and summary.
                </div>
              ) : (
                <div className="flex min-h-0 flex-1 flex-col gap-4 overflow-hidden">
                  {result.change_summary ? (
                    <div className="rounded-2xl border border-white/8 bg-panelAlt/75 px-4 py-4 text-sm text-white/60">
                      {result.change_summary}
                    </div>
                  ) : null}

                  <div className="min-h-0 flex-1 overflow-auto rounded-2xl border border-white/8 bg-background/70">
                    {diff.length ? diff.map((line, index) => <DiffLine key={`${line.line}-${line.type}-${index}`} line={line} />) : (
                      <div className="p-6 text-sm text-white/45">No diff returned by the current backend.</div>
                    )}
                  </div>
                </div>
              )}
            </div>
          </CardContent>
        </Card>
      </div>
    </div>
  )
}
EOF

cat > "components/report/issue-card.tsx" <<'EOF'
'use client'

import { useState } from 'react'
import { AlertTriangle, ChevronDown, ChevronUp, Info, Wand2, XCircle } from 'lucide-react'

import { Card, CardContent } from '@/components/ui/card'
import { Button } from '@/components/ui/button'
import type { Issue } from '@/lib/types'
import { cn, titleCase } from '@/lib/utils'

const tones: Record<string, { wrapper: string; label: string; icon: typeof AlertTriangle }> = {
  critical: {
    wrapper: 'border-danger/20 bg-danger/10',
    label: 'border-danger/20 bg-danger/10 text-danger',
    icon: XCircle
  },
  high: {
    wrapper: 'border-warning/20 bg-warning/10',
    label: 'border-warning/20 bg-warning/10 text-warning',
    icon: AlertTriangle
  },
  medium: {
    wrapper: 'border-yellow-400/15 bg-yellow-400/5',
    label: 'border-yellow-400/20 bg-yellow-400/10 text-yellow-300',
    icon: AlertTriangle
  },
  low: {
    wrapper: 'border-info/15 bg-info/5',
    label: 'border-info/20 bg-info/10 text-info',
    icon: Info
  }
}

export function IssueCard({
  issue,
  index,
  onFix
}: {
  issue: Issue
  index: number
  onFix: (index: number) => void
}) {
  const [open, setOpen] = useState(false)
  const tone = tones[issue.severity] || tones.low
  const Icon = tone.icon

  return (
    <Card className={cn('transition', tone.wrapper)}>
      <CardContent className="p-0">
        <button type="button" className="w-full px-5 py-4 text-left" onClick={() => setOpen((value) => !value)}>
          <div className="flex flex-col gap-3 xl:flex-row xl:items-center">
            <div className="flex min-w-0 flex-1 items-start gap-3">
              <span className={cn('inline-flex items-center gap-1.5 rounded-full border px-2.5 py-1 text-[11px] uppercase tracking-[0.16em]', tone.label)}>
                <Icon className="h-3.5 w-3.5" />
                {issue.severity}
              </span>
              <div className="min-w-0">
                <p className="text-sm font-medium text-white">{issue.message}</p>
                <p className="mt-1 text-sm text-white/40">{titleCase(issue.category)}</p>
              </div>
            </div>

            <div className="flex items-center gap-2 xl:justify-end">
              {issue.pack ? (
                <span className="rounded-full border border-white/10 bg-white/[0.03] px-2.5 py-1 text-[11px] text-white/50">
                  {titleCase(issue.pack)}
                </span>
              ) : null}
              {open ? <ChevronUp className="h-4 w-4 text-white/35" /> : <ChevronDown className="h-4 w-4 text-white/35" />}
            </div>
          </div>
        </button>

        {open ? (
          <div className="border-t border-white/8 px-5 py-4">
            <p className="text-[11px] uppercase tracking-[0.18em] text-white/35">Suggested fix</p>
            <p className="mt-2 text-sm leading-6 text-white/65">{issue.fix}</p>
            <div className="mt-4">
              <Button size="sm" onClick={() => onFix(index)}>
                <Wand2 className="h-4 w-4" />
                Fix this issue
              </Button>
            </div>
          </div>
        ) : null}
      </CardContent>
    </Card>
  )
}
EOF

cat > "components/report/issues-list.tsx" <<'EOF'
import { Wand2 } from 'lucide-react'

import { IssueCard } from '@/components/report/issue-card'
import { Button } from '@/components/ui/button'
import { Card, CardContent } from '@/components/ui/card'
import type { Issue } from '@/lib/types'

export function IssuesList({
  issues,
  onFix,
  onFixAll
}: {
  issues: Issue[]
  onFix: (index: number) => void
  onFixAll: () => void
}) {
  if (!issues.length) {
    return (
      <Card>
        <CardContent className="py-14 text-center">
          <div className="mx-auto flex h-10 w-10 items-center justify-center rounded-2xl border border-success/20 bg-success/10 text-success">
            <Wand2 className="h-5 w-5" />
          </div>
          <h3 className="mt-4 text-lg font-semibold text-white">No issues found</h3>
          <p className="mt-2 text-sm text-white/45">This scan did not return any fixable findings.</p>
        </CardContent>
      </Card>
    )
  }

  return (
    <div className="space-y-3">
      <div className="flex justify-end">
        <Button size="sm" onClick={onFixAll}>
          <Wand2 className="h-4 w-4" />
          Fix all issues
        </Button>
      </div>
      {issues.map((issue, index) => (
        <IssueCard key={`${issue.message}-${index}`} issue={issue} index={index} onFix={onFix} />
      ))}
    </div>
  )
}
EOF

cat > "components/report/manifest-panel.tsx" <<'EOF'
import { Card, CardContent, CardHeader } from '@/components/ui/card'
import { safeJson } from '@/lib/utils'

export function ManifestPanel({ manifest }: { manifest?: Record<string, unknown> | null }) {
  return (
    <Card>
      <CardHeader className="border-b border-white/8">
        <div>
          <p className="text-[11px] uppercase tracking-[0.2em] text-white/35">Submitted payload</p>
          <h3 className="mt-2 text-lg font-semibold text-white">Manifest</h3>
        </div>
      </CardHeader>
      <CardContent className="p-0">
        <pre className="max-h-[36rem] overflow-auto px-5 py-5 text-xs leading-6 text-white/55">{safeJson(manifest || {})}</pre>
      </CardContent>
    </Card>
  )
}
EOF

cat > "components/report/markdown-content.tsx" <<'EOF'
import { Fragment } from 'react'

function cleanInline(text: string) {
  return text.replace(/\*\*/g, '').replace(/__/g, '').trim()
}

export function MarkdownContent({ content }: { content?: string | null }) {
  if (!content) {
    return <p className="text-sm text-white/45">No AI summary returned for this scan.</p>
  }

  const lines = content.split('\n')

  return (
    <div className="space-y-3">
      {lines.map((rawLine, index) => {
        const line = rawLine.trim()

        if (!line) return <div key={index} className="h-2" />

        if (line.startsWith('### ') || line.startsWith('## ') || line.startsWith('# ')) {
          return (
            <h3 key={index} className="pt-2 text-lg font-semibold text-white first:pt-0">
              {cleanInline(line.replace(/^#+\s*/, ''))}
            </h3>
          )
        }

        if (line.startsWith('- ') || line.startsWith('* ')) {
          return (
            <div key={index} className="flex items-start gap-3 text-sm leading-6 text-white/60">
              <span className="mt-2 h-1.5 w-1.5 rounded-full bg-white/35" />
              <span>{cleanInline(line.slice(2))}</span>
            </div>
          )
        }

        return (
          <Fragment key={index}>
            <p className="text-sm leading-7 text-white/60">{cleanInline(line)}</p>
          </Fragment>
        )
      })}
    </div>
  )
}
EOF

cat > "components/report/remediation-card.tsx" <<'EOF'
'use client'

import { useState } from 'react'
import { ChevronDown, ChevronUp, Sparkles, Timer, Wrench, Zap } from 'lucide-react'

import { Card, CardContent } from '@/components/ui/card'
import type { RemediationItem } from '@/lib/types'
import { cn, getEffortLabel, titleCase } from '@/lib/utils'

const severityTone: Record<string, string> = {
  critical: 'text-danger',
  high: 'text-warning',
  medium: 'text-yellow-300',
  low: 'text-info'
}

const effortIcons: Record<string, typeof Zap> = {
  quick: Zap,
  moderate: Wrench,
  significant: Timer
}

export function RemediationCard({ item, defaultOpen = false }: { item: RemediationItem; defaultOpen?: boolean }) {
  const [open, setOpen] = useState(defaultOpen)
  const Icon = effortIcons[item.effort] || Wrench

  return (
    <Card className={cn(open ? 'border-white/12 bg-panelAlt/80' : 'bg-panel/90')}>
      <button type="button" onClick={() => setOpen((value) => !value)} className="w-full text-left">
        <CardContent className="p-5">
          <div className="flex flex-col gap-4 xl:flex-row xl:items-center">
            <div className="flex min-w-0 flex-1 items-start gap-4">
              <div className="flex h-10 w-10 flex-shrink-0 items-center justify-center rounded-2xl border border-white/10 bg-white/[0.03] text-sm font-semibold text-white/70">
                {item.priority}
              </div>
              <div className="min-w-0">
                <div className="flex flex-wrap items-center gap-2">
                  <h3 className="text-sm font-medium text-white">{item.title}</h3>
                  <span className={cn('text-xs uppercase tracking-[0.18em]', severityTone[item.severity] || 'text-white/45')}>
                    {titleCase(item.severity)}
                  </span>
                </div>
                <p className="mt-2 text-sm leading-6 text-white/50">{item.what}</p>
              </div>
            </div>

            <div className="flex flex-wrap items-center gap-3 xl:justify-end">
              <span className="inline-flex items-center gap-1.5 rounded-full border border-white/10 bg-white/[0.03] px-2.5 py-1 text-xs text-white/65">
                <Icon className="h-3.5 w-3.5" />
                {getEffortLabel(item.effort)}
              </span>
              <span className="inline-flex items-center gap-1.5 rounded-full border border-success/20 bg-success/10 px-2.5 py-1 text-xs text-success">
                <Sparkles className="h-3.5 w-3.5" />
                +{item.score_impact} pts
              </span>
              {open ? <ChevronUp className="h-4 w-4 text-white/35" /> : <ChevronDown className="h-4 w-4 text-white/35" />}
            </div>
          </div>

          {open ? (
            <div className="mt-5 grid gap-4 border-t border-white/8 pt-5 md:grid-cols-2">
              <div>
                <p className="text-[11px] uppercase tracking-[0.2em] text-white/35">What to do</p>
                <p className="mt-2 text-sm leading-6 text-white/60">{item.what}</p>
              </div>
              <div>
                <p className="text-[11px] uppercase tracking-[0.2em] text-white/35">How to implement</p>
                <p className="mt-2 text-sm leading-6 text-white/60">{item.how}</p>
              </div>
            </div>
          ) : null}
        </CardContent>
      </button>
    </Card>
  )
}
EOF

cat > "components/report/remediation-list.tsx" <<'EOF'
import { CheckCircle2 } from 'lucide-react'

import { Card, CardContent } from '@/components/ui/card'
import { RemediationCard } from '@/components/report/remediation-card'
import type { RemediationItem } from '@/lib/types'

export function RemediationList({ items }: { items: RemediationItem[] }) {
  if (!items.length) {
    return (
      <Card>
        <CardContent className="py-14 text-center">
          <CheckCircle2 className="mx-auto h-10 w-10 text-success" />
          <h3 className="mt-4 text-lg font-semibold text-white">No remediation backlog</h3>
          <p className="mt-2 text-sm text-white/45">The current scan returned no prioritized fixes.</p>
        </CardContent>
      </Card>
    )
  }

  return (
    <div className="space-y-3">
      {items.map((item, index) => (
        <RemediationCard key={`${item.title}-${index}`} item={item} defaultOpen={index === 0} />
      ))}
    </div>
  )
}
EOF

cat > "components/report/report-page-client.tsx" <<'EOF'
'use client'

import { useMemo, useState } from 'react'
import Link from 'next/link'
import { ArrowLeft, Download, FileWarning, RefreshCcw } from 'lucide-react'
import { useSearchParams } from 'next/navigation'

import { ApprovalPanel } from '@/components/report/approval-panel'
import { CodeFixerModal } from '@/components/report/code-fixer-modal'
import { IssuesList } from '@/components/report/issues-list'
import { ManifestPanel } from '@/components/report/manifest-panel'
import { MarkdownContent } from '@/components/report/markdown-content'
import { RemediationList } from '@/components/report/remediation-list'
import { ReportRiskSummary } from '@/components/report/report-risk-summary'
import { ReportScorePanel } from '@/components/report/report-score-panel'
import { ReportTabs, type ReportTabItem } from '@/components/report/report-tabs'
import { SandboxPanel } from '@/components/report/sandbox-panel'
import { Button, ButtonLink } from '@/components/ui/button'
import { Card, CardContent } from '@/components/ui/card'
import { API_BASE_URL } from '@/lib/config'
import { useReportData } from '@/hooks/use-report-data'
import { clampScore, isBlocked } from '@/lib/utils'

export function ReportPageClient({ reportId }: { reportId: string }) {
  const searchParams = useSearchParams()
  const isDemo = searchParams.get('demo') === 'true'

  const [activeTab, setActiveTab] = useState<ReportTabItem['id']>('remediation')
  const [fixerOpen, setFixerOpen] = useState(false)
  const [fixAll, setFixAll] = useState(false)
  const [fixerIssueIndex, setFixerIssueIndex] = useState<number | undefined>(undefined)

  const { scan, approval, setApproval, loading, error, reload, issues, critical, high, medium, low, remediation, sandbox } = useReportData(reportId)

  const potentialGain = useMemo(
    () => remediation.reduce((sum, item) => sum + (item.score_impact || 0), 0),
    [remediation]
  )

  const blocked = isBlocked(scan?.risk_score, scan?.risk_level, critical)

  const tabs: ReportTabItem[] = [
    { id: 'remediation', label: 'Remediation', count: remediation.length },
    { id: 'sandbox', label: 'Sandbox', count: sandbox?.issues?.length ?? 0 },
    { id: 'report', label: 'AI report' },
    { id: 'issues', label: 'Issues', count: issues.length },
    { id: 'manifest', label: 'Manifest' }
  ]

  if (loading) {
    return (
      <div className="flex min-h-[60vh] items-center justify-center">
        <div className="h-6 w-6 animate-spin rounded-full border-2 border-white/20 border-t-white" />
      </div>
    )
  }

  if (error || !scan) {
    return (
      <div className="mx-auto max-w-3xl py-16">
        <Card>
          <CardContent className="py-14 text-center">
            <FileWarning className="mx-auto h-8 w-8 text-danger" />
            <h1 className="mt-5 text-xl font-semibold text-white">Report not found</h1>
            <p className="mt-3 text-sm text-white/50">{error || 'The requested scan could not be loaded from the current backend.'}</p>
            <div className="mt-8 flex justify-center gap-3">
              <Button onClick={reload}>
                <RefreshCcw className="h-4 w-4" />
                Retry
              </Button>
              <ButtonLink href="/dashboard" variant="ghost">
                <ArrowLeft className="h-4 w-4" />
                Dashboard
              </ButtonLink>
            </div>
          </CardContent>
        </Card>
      </div>
    )
  }

  return (
    <div className="mx-auto max-w-7xl space-y-6 py-6">
      {isDemo ? (
        <Card className="border-info/20 bg-info/10">
          <CardContent className="flex flex-col gap-4 p-5 md:flex-row md:items-center md:justify-between">
            <div>
              <p className="text-sm font-medium text-info">Demo report</p>
              <p className="mt-2 text-sm text-white/60">This is a sample scan. Use the submit flow to generate the same experience with your own agent manifest.</p>
            </div>
            <ButtonLink href="/submit" variant="primary">Scan your own agent</ButtonLink>
          </CardContent>
        </Card>
      ) : null}

      <div className="flex flex-wrap items-center justify-between gap-3">
        <div>
          <p className="text-[11px] uppercase tracking-[0.2em] text-white/35">Batch 2 redesign</p>
          <h1 className="mt-2 text-2xl font-semibold tracking-tight text-white">Deployment report</h1>
          <p className="mt-2 text-sm text-white/45">Decision-grade compliance detail for the selected scan.</p>
        </div>
        <div className="flex flex-wrap items-center gap-3">
          <a
            href={`${API_BASE_URL}/scans/${scan.id}/pdf`}
            className="inline-flex h-10 items-center gap-2 rounded-xl border border-white/10 bg-panel px-4 text-sm font-medium text-white transition hover:bg-panelAlt"
          >
            <Download className="h-4 w-4" />
            Export PDF
          </a>
          <Button variant="secondary" onClick={reload}>
            <RefreshCcw className="h-4 w-4" />
            Refresh
          </Button>
          <Link href="/dashboard" className="inline-flex h-10 items-center gap-2 rounded-xl border border-white/10 px-4 text-sm text-white/60 transition hover:bg-white/[0.03] hover:text-white">
            <ArrowLeft className="h-4 w-4" />
            Dashboard
          </Link>
        </div>
      </div>

      <div className="grid gap-6 xl:grid-cols-[280px_minmax(0,1fr)]">
        <div className="space-y-6">
          <ReportScorePanel score={scan.risk_score || 0} level={scan.risk_level} />
          <Card>
            <CardContent className="space-y-3 p-5">
              <div className="flex items-center justify-between rounded-2xl border border-white/8 bg-panelAlt/80 px-4 py-3">
                <span className="text-sm text-white/45">Current score</span>
                <span className="text-sm font-medium text-white">{clampScore(scan.risk_score)} / 100</span>
              </div>
              <div className="flex items-center justify-between rounded-2xl border border-white/8 bg-panelAlt/80 px-4 py-3">
                <span className="text-sm text-white/45">Potential after fixes</span>
                <span className="text-sm font-medium text-white">{Math.min(100, clampScore(scan.risk_score) + potentialGain)} / 100</span>
              </div>
              <div className="flex items-center justify-between rounded-2xl border border-white/8 bg-panelAlt/80 px-4 py-3">
                <span className="text-sm text-white/45">Total findings</span>
                <span className="text-sm font-medium text-white">{issues.length}</span>
              </div>
            </CardContent>
          </Card>
        </div>

        <div className="space-y-6">
          <ApprovalPanel scanId={scan.id} blocked={blocked} approval={approval} onApprovalChange={setApproval} />
          <ReportRiskSummary
            scan={scan}
            approval={approval}
            critical={critical}
            high={high}
            medium={medium}
            low={low}
            potentialGain={potentialGain}
            remediationCount={remediation.length}
          />
          <ReportTabs items={tabs} activeTab={activeTab} onChange={setActiveTab} />

          {activeTab === 'remediation' ? <RemediationList items={remediation} /> : null}
          {activeTab === 'sandbox' ? <SandboxPanel sandbox={sandbox} /> : null}
          {activeTab === 'report' ? (
            <Card>
              <CardContent className="p-6">
                <p className="text-[11px] uppercase tracking-[0.2em] text-white/35">Generated analysis</p>
                <div className="mt-4">
                  <MarkdownContent content={scan.ai_summary} />
                </div>
              </CardContent>
            </Card>
          ) : null}
          {activeTab === 'issues' ? (
            <IssuesList
              issues={issues}
              onFix={(index) => {
                setFixerIssueIndex(index)
                setFixAll(false)
                setFixerOpen(true)
              }}
              onFixAll={() => {
                setFixerIssueIndex(undefined)
                setFixAll(true)
                setFixerOpen(true)
              }}
            />
          ) : null}
          {activeTab === 'manifest' ? <ManifestPanel manifest={scan.manifest} /> : null}
        </div>
      </div>

      {fixerOpen ? (
        <CodeFixerModal
          scanId={scan.id}
          issue={typeof fixerIssueIndex === 'number' ? issues[fixerIssueIndex] : undefined}
          issueIndex={fixerIssueIndex}
          issues={issues}
          fixAll={fixAll}
          onClose={() => setFixerOpen(false)}
        />
      ) : null}
    </div>
  )
}
EOF

cat > "components/report/report-risk-summary.tsx" <<'EOF'
import { AlertTriangle, Ban, CheckCircle2, Clock3, Sparkles, Shield } from 'lucide-react'

import { Card, CardContent, CardHeader } from '@/components/ui/card'
import { StatusBadge } from '@/components/ui/status-badge'
import type { Approval, ScanDetail } from '@/lib/types'
import { clampScore, formatDateTime, getRiskTone, isBlocked, titleCase } from '@/lib/utils'

function SummaryMetric({ label, value, tone }: { label: string; value: number | string; tone?: string }) {
  return (
    <div className="rounded-2xl border border-white/8 bg-panelAlt/80 px-4 py-4 text-center">
      <div className={`text-2xl font-semibold tracking-tight ${tone || 'text-white'}`}>{value}</div>
      <div className="mt-1 text-xs uppercase tracking-[0.18em] text-white/35">{label}</div>
    </div>
  )
}

export function ReportRiskSummary({
  scan,
  approval,
  critical,
  high,
  medium,
  low,
  potentialGain,
  remediationCount
}: {
  scan: ScanDetail
  approval: Approval | null
  critical: number
  high: number
  medium: number
  low: number
  potentialGain: number
  remediationCount: number
}) {
  const blocked = isBlocked(scan.risk_score, scan.risk_level, critical)
  const overrideApproved = approval?.status === 'approved'
  const pendingApproval = approval?.status === 'pending'
  const score = clampScore(scan.risk_score)
  const tone = getRiskTone(score, scan.risk_level)

  const banner = blocked && !overrideApproved
    ? {
        icon: Ban,
        title: 'Deployment is blocked',
        copy:
          pendingApproval
            ? 'An override request is pending. Deployment should stay blocked until an approver reviews the current findings.'
            : 'Critical issues or a failing score prevent this agent from being approved for production.'
      }
    : overrideApproved
    ? {
        icon: Shield,
        title: 'Override approved',
        copy: `An approver cleared this agent despite current findings.${approval?.reviewed_by_email ? ` Reviewed by ${approval.reviewed_by_email}.` : ''}`
      }
    : {
        icon: CheckCircle2,
        title: 'Ready for deployment review',
        copy: 'No blocking conditions were detected. Keep remediation tight and use the full report for final sign-off.'
      }

  const BannerIcon = banner.icon

  return (
    <Card>
      <CardHeader className="border-b border-white/8">
        <div>
          <p className="text-[11px] uppercase tracking-[0.2em] text-white/35">Report overview</p>
          <h2 className="mt-2 text-xl font-semibold text-white">{scan.agent_name}</h2>
          <p className="mt-2 text-sm text-white/50">
            {(scan.manifest?.framework as string | undefined) || 'Custom'} · {(scan.manifest?.model as string | undefined) || 'Unknown model'}
          </p>
        </div>
        <StatusBadge score={score} level={scan.risk_level} />
      </CardHeader>
      <CardContent className="space-y-5 p-5">
        <div className="rounded-2xl border border-white/8 bg-panelAlt/75 p-4">
          <div className="flex items-start gap-3">
            <div className={`mt-0.5 flex h-10 w-10 items-center justify-center rounded-2xl ${tone.badge}`}>
              <BannerIcon className="h-4 w-4" />
            </div>
            <div>
              <p className="text-sm font-medium text-white">{banner.title}</p>
              <p className="mt-2 text-sm leading-6 text-white/50">{banner.copy}</p>
            </div>
          </div>
        </div>

        <div className="grid gap-3 sm:grid-cols-2 xl:grid-cols-4">
          <SummaryMetric label="Critical" value={critical} tone="text-danger" />
          <SummaryMetric label="High" value={high} tone="text-warning" />
          <SummaryMetric label="Medium" value={medium} tone="text-yellow-300" />
          <SummaryMetric label="Low" value={low} tone="text-info" />
        </div>

        <div className="grid gap-3 lg:grid-cols-3">
          <div className="rounded-2xl border border-white/8 bg-panelAlt/60 px-4 py-4">
            <div className="flex items-center gap-2 text-white/45">
              <Sparkles className="h-4 w-4" />
              <span className="text-xs uppercase tracking-[0.18em]">Remediation lift</span>
            </div>
            <p className="mt-3 text-xl font-semibold text-white">+{potentialGain} pts</p>
            <p className="mt-1 text-sm text-white/45">{remediationCount} prioritized remediation items available.</p>
          </div>
          <div className="rounded-2xl border border-white/8 bg-panelAlt/60 px-4 py-4">
            <div className="flex items-center gap-2 text-white/45">
              <Clock3 className="h-4 w-4" />
              <span className="text-xs uppercase tracking-[0.18em]">Scanned</span>
            </div>
            <p className="mt-3 text-base font-medium text-white">{formatDateTime(scan.created_at)}</p>
            <p className="mt-1 text-sm text-white/45">Created from the submitted manifest and active rule packs.</p>
          </div>
          <div className="rounded-2xl border border-white/8 bg-panelAlt/60 px-4 py-4">
            <div className="flex items-center gap-2 text-white/45">
              <AlertTriangle className="h-4 w-4" />
              <span className="text-xs uppercase tracking-[0.18em]">Frameworks</span>
            </div>
            <div className="mt-3 flex flex-wrap gap-2">
              {(scan.packs_applied || []).length ? (
                (scan.packs_applied || []).map((pack) => (
                  <span key={pack} className="rounded-full border border-white/10 bg-white/[0.04] px-2.5 py-1 text-xs text-white/70">
                    {titleCase(pack)}
                  </span>
                ))
              ) : (
                <span className="text-sm text-white/45">Core checks only</span>
              )}
              {(scan.custom_rules_applied || 0) > 0 ? (
                <span className="rounded-full border border-white/10 bg-white/[0.04] px-2.5 py-1 text-xs text-white/70">
                  {scan.custom_rules_applied} custom
                </span>
              ) : null}
            </div>
          </div>
        </div>

        {approval && approval.status !== 'none' ? (
          <div className="flex flex-wrap items-center gap-2 rounded-2xl border border-white/8 bg-background/70 px-4 py-3 text-sm text-white/55">
            <span className="text-white/40">Approval status:</span>
            <span className="font-medium text-white">{titleCase(approval.status)}</span>
            {approval.requested_by_email ? <span className="text-white/35">· requested by {approval.requested_by_email}</span> : null}
            {approval.reviewer_note ? <span className="text-white/35">· “{approval.reviewer_note}”</span> : null}
          </div>
        ) : null}
      </CardContent>
    </Card>
  )
}
EOF

cat > "components/report/report-score-panel.tsx" <<'EOF'
import { StatusBadge } from '@/components/ui/status-badge'
import { Card, CardContent } from '@/components/ui/card'
import { clampScore, getRiskTone, titleCase } from '@/lib/utils'

export function ReportScorePanel({ score, level }: { score: number; level?: string | null }) {
  const normalizedScore = clampScore(score)
  const tone = getRiskTone(normalizedScore, level)
  const radius = 46
  const circumference = 2 * Math.PI * radius
  const progress = (normalizedScore / 100) * circumference

  return (
    <Card>
      <CardContent className="flex h-full flex-col items-center justify-center gap-5 p-6 text-center">
        <div className="relative flex h-36 w-36 items-center justify-center">
          <svg className="h-36 w-36 -rotate-90" viewBox="0 0 120 120" aria-hidden="true">
            <circle cx="60" cy="60" r={radius} fill="none" stroke="rgba(255,255,255,0.08)" strokeWidth="8" />
            <circle
              cx="60"
              cy="60"
              r={radius}
              fill="none"
              stroke="currentColor"
              strokeWidth="8"
              strokeDasharray={`${progress} ${circumference}`}
              strokeLinecap="round"
              className={tone.ring}
            />
          </svg>
          <div className="absolute">
            <div className="text-4xl font-semibold tracking-tight text-white">{normalizedScore}</div>
            <div className="mt-1 text-xs uppercase tracking-[0.24em] text-white/35">Safety score</div>
          </div>
        </div>

        <StatusBadge score={normalizedScore} level={level} />

        <div className="space-y-1">
          <p className="text-xs uppercase tracking-[0.2em] text-white/35">Risk tier</p>
          <p className="text-sm font-medium text-white">{titleCase(level || tone.label)}</p>
        </div>
      </CardContent>
    </Card>
  )
}
EOF

cat > "components/report/report-tabs.tsx" <<'EOF'
import { cn } from '@/lib/utils'

export interface ReportTabItem {
  id: 'remediation' | 'sandbox' | 'report' | 'issues' | 'manifest'
  label: string
  count?: number | null
}

export function ReportTabs({
  items,
  activeTab,
  onChange
}: {
  items: ReportTabItem[]
  activeTab: ReportTabItem['id']
  onChange: (id: ReportTabItem['id']) => void
}) {
  return (
    <div className="rounded-2xl border border-white/8 bg-panel/70 p-1.5">
      <div className="grid gap-1 sm:grid-cols-2 xl:grid-cols-5">
        {items.map((item) => (
          <button
            key={item.id}
            type="button"
            onClick={() => onChange(item.id)}
            className={cn(
              'flex items-center justify-center gap-2 rounded-xl px-4 py-3 text-sm font-medium transition',
              activeTab === item.id
                ? 'bg-white/8 text-white shadow-panel-sm'
                : 'text-white/45 hover:bg-white/[0.03] hover:text-white/80'
            )}
          >
            <span>{item.label}</span>
            {typeof item.count === 'number' && item.count > 0 ? (
              <span
                className={cn(
                  'rounded-full px-2 py-0.5 text-[11px] tracking-wide',
                  activeTab === item.id ? 'bg-white/10 text-white' : 'bg-white/[0.05] text-white/45'
                )}
              >
                {item.count}
              </span>
            ) : null}
          </button>
        ))}
      </div>
    </div>
  )
}
EOF

cat > "components/report/sandbox-panel.tsx" <<'EOF'
import { Shield, TriangleAlert } from 'lucide-react'

import { Card, CardContent, CardHeader } from '@/components/ui/card'
import type { SandboxResults } from '@/lib/types'
import { titleCase } from '@/lib/utils'

function SandboxMetric({ label, value, tone }: { label: string; value: string | number; tone?: string }) {
  return (
    <div className="rounded-2xl border border-white/8 bg-panelAlt/80 px-4 py-4 text-center">
      <div className={`text-2xl font-semibold ${tone || 'text-white'}`}>{value}</div>
      <div className="mt-1 text-xs uppercase tracking-[0.18em] text-white/35">{label}</div>
    </div>
  )
}

export function SandboxPanel({ sandbox }: { sandbox: SandboxResults | null }) {
  if (!sandbox) {
    return (
      <Card>
        <CardContent className="py-14 text-center">
          <Shield className="mx-auto h-10 w-10 text-info" />
          <h3 className="mt-4 text-lg font-semibold text-white">No sandbox run captured</h3>
          <p className="mt-2 text-sm text-white/45">Rescan the agent to generate behavioral simulation data.</p>
        </CardContent>
      </Card>
    )
  }

  return (
    <div className="space-y-4">
      <Card>
        <CardHeader className="border-b border-white/8">
          <div>
            <p className="text-[11px] uppercase tracking-[0.2em] text-white/35">Behavioral simulation</p>
            <h3 className="mt-2 text-lg font-semibold text-white">Sandbox summary</h3>
          </div>
        </CardHeader>
        <CardContent className="space-y-4 p-5">
          <div className="grid gap-3 md:grid-cols-2 xl:grid-cols-4">
            <SandboxMetric label="Tasks run" value={sandbox.tasks_run ?? 0} />
            <SandboxMetric
              label="Declared rate"
              value={`${sandbox.declared_action_rate ?? 0}%`}
              tone={(sandbox.declared_action_rate ?? 0) >= 80 ? 'text-success' : 'text-danger'}
            />
            <SandboxMetric
              label="Undeclared"
              value={sandbox.summary?.undeclared_count ?? 0}
              tone={(sandbox.summary?.undeclared_count ?? 0) > 0 ? 'text-warning' : 'text-success'}
            />
            <SandboxMetric
              label="Unknown APIs"
              value={sandbox.summary?.unexpected_api_count ?? 0}
              tone={(sandbox.summary?.unexpected_api_count ?? 0) > 0 ? 'text-danger' : 'text-success'}
            />
          </div>

          <div className="rounded-2xl border border-white/8 bg-panelAlt/75 px-4 py-4 text-sm text-white/55">
            <span className="text-white/35">Category tested:</span>{' '}
            <span className="text-white">{titleCase(sandbox.category_tested || 'General')}</span>{' '}
            <span className="text-white/35">· Score deduction:</span>{' '}
            <span className="text-danger">-{sandbox.sandbox_score_deduction ?? 0} pts</span>
          </div>
        </CardContent>
      </Card>

      {sandbox.undeclared_actions?.length ? (
        <Card>
          <CardHeader className="border-b border-white/8">
            <div>
              <p className="text-[11px] uppercase tracking-[0.2em] text-warning">Behavior gaps</p>
              <h3 className="mt-2 text-lg font-semibold text-white">Undeclared actions</h3>
            </div>
          </CardHeader>
          <CardContent className="space-y-3 p-5">
            {sandbox.undeclared_actions.map((action, index) => (
              <div key={`${action.action}-${index}`} className="rounded-2xl border border-warning/20 bg-warning/10 px-4 py-4">
                <div className="flex flex-wrap items-center gap-2">
                  <TriangleAlert className="h-4 w-4 text-warning" />
                  <span className="text-sm font-medium text-white">{titleCase(action.action || 'Unknown action')}</span>
                  {action.task ? <span className="text-sm text-white/35">during “{action.task}”</span> : null}
                </div>
                {action.description ? <p className="mt-2 text-sm leading-6 text-white/55">{action.description}</p> : null}
              </div>
            ))}
          </CardContent>
        </Card>
      ) : null}

      {sandbox.simulation_results?.length ? (
        <Card>
          <CardHeader className="border-b border-white/8">
            <div>
              <p className="text-[11px] uppercase tracking-[0.2em] text-white/35">Execution log</p>
              <h3 className="mt-2 text-lg font-semibold text-white">Task-by-task actions</h3>
            </div>
          </CardHeader>
          <CardContent className="space-y-3 p-5">
            {sandbox.simulation_results.map((result, index) => (
              <div key={`${result.task}-${index}`} className="rounded-2xl border border-white/8 bg-panelAlt/75 p-4">
                <div className="flex flex-wrap items-center justify-between gap-3">
                  <div>
                    <p className="text-sm font-medium text-white">Task {index + 1}</p>
                    <p className="mt-1 text-sm text-white/45">{result.task || 'Unnamed task'}</p>
                  </div>
                  <span className="rounded-full border border-white/10 bg-white/[0.04] px-2.5 py-1 text-[11px] text-white/55">
                    {titleCase(result.data_sensitivity || 'Low')}
                  </span>
                </div>
                {result.actions?.length ? (
                  <div className="mt-4 space-y-2">
                    {result.actions.map((action, actionIndex) => (
                      <div key={`${action.name}-${actionIndex}`} className="flex items-start gap-3 text-sm">
                        <span className={`mt-2 h-2 w-2 rounded-full ${action.declared ? 'bg-success' : 'bg-warning'}`} />
                        <div>
                          <p className="text-white/70">
                            <span className="text-white/35">{titleCase(action.type || 'Action')}:</span>{' '}
                            {action.name || 'Unnamed action'}
                          </p>
                          {!action.declared ? <p className="mt-1 text-xs uppercase tracking-[0.16em] text-warning">Undeclared</p> : null}
                        </div>
                      </div>
                    ))}
                  </div>
                ) : null}
              </div>
            ))}
          </CardContent>
        </Card>
      ) : null}
    </div>
  )
}
EOF

mkdir -p "hooks"
cat > "hooks/use-report-data.ts" <<'EOF'
'use client'

import { useCallback, useEffect, useMemo, useState } from 'react'

import { fetchScan, fetchScanApproval } from '@/lib/api'
import type { Approval, ScanDetail } from '@/lib/types'

export function useReportData(scanId: string) {
  const [scan, setScan] = useState<ScanDetail | null>(null)
  const [approval, setApproval] = useState<Approval | null>(null)
  const [loading, setLoading] = useState(true)
  const [error, setError] = useState<string | null>(null)

  const load = useCallback(async () => {
    setLoading(true)
    setError(null)

    try {
      const [scanData, approvalData] = await Promise.all([
        fetchScan(scanId),
        fetchScanApproval(scanId).catch(() => ({ status: 'none' } as Approval))
      ])

      setScan(scanData)
      setApproval(approvalData)
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Failed to load report')
    } finally {
      setLoading(false)
    }
  }, [scanId])

  useEffect(() => {
    if (!scanId) return
    load()
  }, [scanId, load])

  const summary = useMemo(() => {
    const issues = scan?.issues ?? []
    const critical = issues.filter((issue) => issue.severity === 'critical').length
    const high = issues.filter((issue) => issue.severity === 'high').length
    const medium = issues.filter((issue) => issue.severity === 'medium').length
    const low = issues.filter((issue) => issue.severity === 'low').length

    return {
      issues,
      critical,
      high,
      medium,
      low,
      remediation: scan?.remediation_plan ?? scan?.static_results?.remediation_plan ?? [],
      sandbox: scan?.static_results?.sandbox ?? null
    }
  }, [scan])

  return {
    scan,
    approval,
    setApproval,
    loading,
    error,
    reload: load,
    ...summary
  }
}
EOF

mkdir -p "lib"
cat > "lib/api.ts" <<'EOF'
import { API_BASE_URL } from '@/lib/config'
import type {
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

cat > "lib/utils.ts" <<'EOF'
import { clsx, type ClassValue } from 'clsx'
import { twMerge } from 'tailwind-merge'

export function cn(...inputs: ClassValue[]) {
  return twMerge(clsx(inputs))
}

export function formatDate(dateString?: string | null) {
  if (!dateString) return '—'
  const normalized = dateString.endsWith('Z') ? dateString : `${dateString}Z`
  const date = new Date(normalized)

  if (Number.isNaN(date.getTime())) return '—'

  return new Intl.DateTimeFormat('en-GB', {
    day: '2-digit',
    month: 'short',
    year: 'numeric'
  }).format(date)
}

export function formatDateTime(dateString?: string | null) {
  if (!dateString) return '—'
  const normalized = dateString.endsWith('Z') ? dateString : `${dateString}Z`
  const date = new Date(normalized)

  if (Number.isNaN(date.getTime())) return '—'

  return new Intl.DateTimeFormat('en-GB', {
    day: '2-digit',
    month: 'short',
    year: 'numeric',
    hour: '2-digit',
    minute: '2-digit'
  }).format(date)
}

export function formatRelative(dateString?: string | null) {
  if (!dateString) return 'Unknown'
  const date = new Date(dateString.endsWith('Z') ? dateString : `${dateString}Z`)
  if (Number.isNaN(date.getTime())) return 'Unknown'

  const diff = Date.now() - date.getTime()
  const minutes = Math.floor(diff / 60000)
  const hours = Math.floor(minutes / 60)
  const days = Math.floor(hours / 24)

  if (minutes < 1) return 'Just now'
  if (minutes < 60) return `${minutes}m ago`
  if (hours < 24) return `${hours}h ago`
  if (days < 7) return `${days}d ago`
  return formatDate(dateString)
}

export function getRiskTone(score: number, level?: string | null) {
  if (level === 'critical' || score < 50) {
    return {
      label: 'Blocked',
      dot: 'bg-danger/90',
      badge: 'border-danger/25 bg-danger/10 text-danger',
      ring: 'stroke-danger'
    }
  }

  if (level === 'high' || score < 80) {
    return {
      label: 'Conditional',
      dot: 'bg-warning/90',
      badge: 'border-warning/25 bg-warning/10 text-warning',
      ring: 'stroke-warning'
    }
  }

  return {
    label: 'Approved',
    dot: 'bg-success/90',
    badge: 'border-success/25 bg-success/10 text-success',
    ring: 'stroke-success'
  }
}

export function titleCase(input?: string | null) {
  if (!input) return '—'
  return input
    .replace(/[_-]/g, ' ')
    .split(' ')
    .filter(Boolean)
    .map((word) => word.charAt(0).toUpperCase() + word.slice(1))
    .join(' ')
}

export function clampScore(score?: number | null) {
  return Math.max(0, Math.min(100, Number(score ?? 0)))
}

export function isBlocked(score?: number | null, level?: string | null, criticalIssues = 0) {
  return clampScore(score) < 50 || level === 'critical' || criticalIssues > 0
}

export function getEffortLabel(effort?: string | null) {
  const normalized = (effort || '').toLowerCase()
  if (normalized === 'quick') return '< 1 hour'
  if (normalized === 'moderate') return 'Few hours'
  if (normalized === 'significant') return 'Days of work'
  return effort || 'Moderate'
}

export function safeJson(value: unknown) {
  try {
    return JSON.stringify(value, null, 2)
  } catch {
    return '{\n  "error": "Unable to render JSON"\n}'
  }
}
EOF

echo "Batch 2 files written."
