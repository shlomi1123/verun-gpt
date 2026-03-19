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
