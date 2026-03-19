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
