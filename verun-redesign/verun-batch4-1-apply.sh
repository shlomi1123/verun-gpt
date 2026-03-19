#!/usr/bin/env bash
set -euo pipefail

ROOT="${1:-.}"
cd "$ROOT"

mkdir -p "lib"
cat > "lib/catalog.ts" <<'EOF'
export interface FrameworkOption {
  id: string
  label: string
  description: string
}

export interface PackDefinition {
  id: string
  name: string
  description: string
  checks: string[]
  audience?: string
}

export interface AdditionalCheckDefinition {
  id: string
  name: string
  description: string
}

export interface CustomRuleDraft {
  id: string
  title: string
  severity: 'critical' | 'high' | 'medium' | 'low'
  category: string
  detection: string
  fix: string
}

export const FRAMEWORK_OPTIONS: FrameworkOption[] = [
  {
    id: 'langchain',
    label: 'LangChain',
    description: 'Agents orchestrated with chains, tools, memory, and custom routing.'
  },
  {
    id: 'openai-agents',
    label: 'OpenAI Agents',
    description: 'Assistants or agentic workflows built around OpenAI tool use.'
  },
  {
    id: 'autogen',
    label: 'AutoGen',
    description: 'Multi-agent flows with collaboration between specialized agents.'
  },
  {
    id: 'crew-ai',
    label: 'CrewAI',
    description: 'Role-based agent teams with tasks, tools, and delegated workflows.'
  },
  {
    id: 'custom',
    label: 'Custom / Other',
    description: 'Use this when the agent does not cleanly match a supported framework.'
  }
]

export const MODEL_OPTIONS = [
  'gpt-4.1',
  'gpt-4o',
  'gpt-4',
  'claude-3.7-sonnet',
  'claude-3.5-sonnet',
  'gemini-2.0-flash',
  'llama-3.3-70b',
  'mistral-large'
]

export const PACK_LIBRARY: PackDefinition[] = [
  {
    id: 'enterprise_it',
    name: 'Enterprise IT',
    audience: 'Internal enterprise tools',
    description: 'Checks for risky internal permissions, privileged actions, data movement, and undeclared automation behavior.',
    checks: [
      'Overbroad permission scopes',
      'Shell and admin-action usage',
      'CRM / ticketing write behavior',
      'Undeclared actions in sandbox runs'
    ]
  },
  {
    id: 'customer_support',
    name: 'Customer Support',
    audience: 'Support and operations agents',
    description: 'Focuses on customer data access, outbound communications, and system mutation during service workflows.',
    checks: [
      'Read/write access to customer records',
      'Email or messaging actions',
      'Data leakage through summaries',
      'Unsafe escalation flows'
    ]
  },
  {
    id: 'finance',
    name: 'Finance',
    audience: 'Payments, accounting, treasury, and payroll',
    description: 'Adds review logic for financial data handling, transaction changes, approval risk, and sensitive exports.',
    checks: [
      'High-risk mutation of financial records',
      'Approvals or payment workflow bypass',
      'Sensitive finance data exposure',
      'Third-party financial API usage'
    ]
  },
  {
    id: 'healthcare',
    name: 'Healthcare',
    audience: 'Clinical, patient, and care workflows',
    description: 'Oriented around sensitive health data, patient communication, and high-impact decision support.',
    checks: [
      'PHI / medical record exposure',
      'Unsafe medical action suggestions',
      'Undeclared access to patient systems',
      'Communication or escalation failures'
    ]
  }
]

export const ADDITIONAL_CHECKS: AdditionalCheckDefinition[] = [
  {
    id: 'sandbox_strict_mode',
    name: 'Strict sandbox review',
    description: 'Raises sensitivity around undeclared behavior, unexpected APIs, and off-path actions.'
  },
  {
    id: 'pii_guardrails',
    name: 'PII guardrails',
    description: 'Adds extra scrutiny for identity, customer, and personal information handling.'
  },
  {
    id: 'outbound_comms_review',
    name: 'Outbound communications review',
    description: 'Flags risky messaging, emailing, or escalation behavior triggered by the agent.'
  },
  {
    id: 'privileged_action_review',
    name: 'Privileged action review',
    description: 'Focuses on admin, write, delete, and high-impact workflow actions.'
  }
]

export function formatCustomRule(rule: CustomRuleDraft) {
  return `${rule.title} | severity=${rule.severity} | category=${rule.category} | detect=${rule.detection} | fix=${rule.fix}`
}
EOF

cat > "components/app/app-sidebar.tsx" <<'EOF'
'use client'

import Link from 'next/link'
import { usePathname } from 'next/navigation'
import { BarChart3, BadgeCheck, Boxes, Bot, KeyRound, LayoutDashboard, Send, Sparkles } from 'lucide-react'

import { cn } from '@/lib/utils'

const items = [
  {
    href: '/dashboard',
    label: 'Dashboard',
    icon: LayoutDashboard
  },
  {
    href: '/submit',
    label: 'Submit',
    icon: Send
  },
  {
    href: '/approvals',
    label: 'Approvals',
    icon: BadgeCheck
  },
  {
    href: '/api-keys',
    label: 'API Keys',
    icon: KeyRound
  },
  {
    href: '/frameworks',
    label: 'Frameworks',
    icon: Boxes
  },
  {
    href: '/demo',
    label: 'Demo',
    icon: Sparkles
  }
]

export function AppSidebar() {
  const pathname = usePathname()

  return (
    <aside className="hidden w-[272px] shrink-0 border-r border-white/6 bg-panel/70 lg:block">
      <div className="flex h-full flex-col px-4 py-5">
        <div className="flex items-center gap-3 px-3 pb-6">
          <div className="flex h-11 w-11 items-center justify-center rounded-2xl border border-white/10 bg-white/[0.04] shadow-panel-sm">
            <Bot className="h-5 w-5 text-white" />
          </div>
          <div>
            <p className="text-[11px] uppercase tracking-[0.22em] text-white/35">Verun</p>
            <p className="mt-1 text-sm text-white/80">Agent Compliance OS</p>
          </div>
        </div>

        <nav className="space-y-1.5">
          {items.map((item) => {
            const active = pathname === item.href || pathname.startsWith(`${item.href}/`)
            const Icon = item.icon

            return (
              <Link
                key={item.href}
                href={item.href}
                className={cn(
                  'group flex items-center gap-3 rounded-2xl px-3.5 py-3 text-sm transition-colors',
                  active
                    ? 'bg-white/[0.06] text-white shadow-panel-sm'
                    : 'text-white/45 hover:bg-white/[0.03] hover:text-white/80'
                )}
              >
                <Icon className={cn('h-4 w-4', active ? 'text-white' : 'text-white/35 group-hover:text-white/70')} />
                <span>{item.label}</span>
              </Link>
            )
          })}
        </nav>

        <div className="mt-auto rounded-3xl border border-white/8 bg-white/[0.03] p-4">
          <div className="flex items-center gap-3">
            <div className="flex h-10 w-10 items-center justify-center rounded-2xl border border-white/10 bg-background/70">
              <BarChart3 className="h-4 w-4 text-white/65" />
            </div>
            <div>
              <p className="text-xs uppercase tracking-[0.18em] text-white/30">Review loop</p>
              <p className="mt-1 text-sm text-white/75">Scan → report → approve</p>
            </div>
          </div>
          <p className="mt-4 text-sm leading-6 text-white/45">
            Use Submit to launch a scan, Dashboard to track results, Reports to remediate, and Approvals to manage exceptions.
          </p>
        </div>
      </div>
    </aside>
  )
}
EOF

cat > "components/dashboard/dashboard-page-client.tsx" <<'EOF'
'use client'

import { useMemo } from 'react'
import { useOrganization, useUser } from '@clerk/nextjs'
import { AlertTriangle, CheckCircle2, ShieldAlert, Sparkles } from 'lucide-react'

import { DashboardEmptyState } from '@/components/dashboard/dashboard-empty-state'
import { MetricCard } from '@/components/dashboard/metric-card'
import { ScanTable } from '@/components/dashboard/scan-table'
import { Card, CardContent, CardHeader } from '@/components/ui/card'
import { useDashboardData } from '@/hooks/use-dashboard-data'

export function DashboardPageClient() {
  const { user } = useUser()
  const { organization } = useOrganization()
  const { scans, stats, loading, error, refresh, deletingId, handleDelete } = useDashboardData({
    userId: user?.id,
    orgId: organization?.id
  })

  const metrics = useMemo(
    () => [
      {
        title: 'Total scans',
        value: stats?.total_scans ?? 0,
        description: 'All agent evaluations in the current workspace',
        icon: Sparkles
      },
      {
        title: 'Completed',
        value: stats?.completed_scans ?? 0,
        description: 'Scans with finished analysis and reports',
        icon: CheckCircle2
      },
      {
        title: 'Average score',
        value: stats?.avg_risk_score ? Math.round(stats.avg_risk_score) : 0,
        description: 'Mean deployment readiness across completed scans',
        icon: ShieldAlert
      },
      {
        title: 'Critical findings',
        value: stats?.risk_breakdown?.critical ?? 0,
        description: 'Scans currently blocked by critical issues',
        icon: AlertTriangle,
        tone: 'danger' as const
      }
    ],
    [stats]
  )

  return (
    <div className="mx-auto max-w-7xl space-y-6">
      <section className="flex flex-col gap-3 lg:flex-row lg:items-end lg:justify-between">
        <div>
          <h1 className="text-2xl font-semibold tracking-tight text-white sm:text-3xl">Compliance command center</h1>
          <p className="mt-3 max-w-2xl text-sm leading-6 text-white/45 sm:text-base">
            Review agent scans, watch deployment risk move in real time, and jump directly into detailed reports and remediation.
          </p>
        </div>
      </section>

      <section className="grid gap-4 md:grid-cols-2 xl:grid-cols-4">
        {metrics.map((metric) => (
          <MetricCard key={metric.title} {...metric} loading={loading} />
        ))}
      </section>

      <section className="grid gap-6 xl:grid-cols-[1.6fr_minmax(280px,0.8fr)]">
        <Card>
          <CardHeader className="border-b border-white/8">
            <div>
              <p className="text-[11px] uppercase tracking-[0.2em] text-white/35">Recent scans</p>
              <h2 className="mt-2 text-lg font-semibold text-white">Deployment decisions</h2>
            </div>
          </CardHeader>
          <CardContent className="p-0">
            {error ? (
              <div className="flex flex-col items-start gap-4 px-6 py-8 text-sm text-white/55">
                <p>{error}</p>
                <button
                  onClick={refresh}
                  className="rounded-xl border border-white/10 bg-white/[0.04] px-4 py-2 text-sm text-white transition hover:bg-white/[0.08]"
                >
                  Retry
                </button>
              </div>
            ) : scans.length === 0 && !loading ? (
              <div className="p-4">
                <DashboardEmptyState />
              </div>
            ) : (
              <ScanTable scans={scans} loading={loading} deletingId={deletingId} onDelete={handleDelete} />
            )}
          </CardContent>
        </Card>

        <Card>
          <CardHeader className="border-b border-white/8">
            <div>
              <p className="text-[11px] uppercase tracking-[0.2em] text-white/35">Risk distribution</p>
              <h2 className="mt-2 text-lg font-semibold text-white">Current exposure</h2>
            </div>
          </CardHeader>
          <CardContent className="space-y-4 p-5">
            {[
              ['Critical', stats?.risk_breakdown?.critical ?? 0, 'bg-danger/90'],
              ['High', stats?.risk_breakdown?.high ?? 0, 'bg-warning/90'],
              ['Medium', stats?.risk_breakdown?.medium ?? 0, 'bg-yellow-400/90'],
              ['Low', stats?.risk_breakdown?.low ?? 0, 'bg-info/90']
            ].map(([label, value, tone]) => {
              const total = scans.length || 1
              const width = `${Math.min(100, (Number(value) / total) * 100)}%`

              return (
                <div key={String(label)} className="space-y-2">
                  <div className="flex items-center justify-between text-sm text-white/55">
                    <div className="flex items-center gap-2">
                      <span className={`h-2.5 w-2.5 rounded-full ${tone}`} />
                      <span>{label}</span>
                    </div>
                    <span className="font-medium text-white">{value}</span>
                  </div>
                  <div className="h-2 rounded-full bg-white/[0.04]">
                    <div className={`h-2 rounded-full ${tone}`} style={{ width }} />
                  </div>
                </div>
              )
            })}

            <div className="rounded-2xl border border-white/8 bg-white/[0.03] p-4">
              <p className="text-xs uppercase tracking-[0.18em] text-white/35">How to use this view</p>
              <p className="mt-3 text-sm leading-6 text-white/50">
                Open recent scans to review risk, remediation, and approvals. Use this page as the operational entry point for active agent reviews.
              </p>
            </div>
          </CardContent>
        </Card>
      </section>
    </div>
  )
}
EOF

cat > "components/dashboard/scan-table.tsx" <<'EOF'
'use client'

import Link from 'next/link'
import { Loader2, Trash2 } from 'lucide-react'

import type { ScanSummary } from '@/lib/types'
import { formatRelative, getRiskTone } from '@/lib/utils'
import { ScoreRing } from '@/components/dashboard/score-ring'
import { StatusBadge } from '@/components/ui/status-badge'

function TableSkeletonRow() {
  return (
    <tr className="border-b border-white/6 last:border-b-0">
      <td className="px-6 py-4"><div className="h-4 w-36 animate-pulse rounded bg-white/[0.06]" /></td>
      <td className="px-6 py-4"><div className="h-4 w-20 animate-pulse rounded bg-white/[0.06]" /></td>
      <td className="px-6 py-4"><div className="h-4 w-24 animate-pulse rounded bg-white/[0.06]" /></td>
      <td className="px-6 py-4"><div className="h-4 w-16 animate-pulse rounded bg-white/[0.06]" /></td>
      <td className="px-6 py-4"><div className="h-4 w-24 animate-pulse rounded bg-white/[0.06]" /></td>
      <td className="px-6 py-4"><div className="h-9 w-20 animate-pulse rounded-xl bg-white/[0.06]" /></td>
    </tr>
  )
}

export function ScanTable({
  scans,
  loading,
  deletingId,
  onDelete
}: {
  scans: ScanSummary[]
  loading: boolean
  deletingId: string | null
  onDelete: (id: string) => Promise<void>
}) {
  return (
    <div className="overflow-x-auto">
      <table className="min-w-full border-collapse text-left">
        <thead>
          <tr className="border-b border-white/6 text-xs uppercase tracking-[0.18em] text-white/35">
            <th className="px-6 py-4 font-medium">Agent</th>
            <th className="px-6 py-4 font-medium">Status</th>
            <th className="px-6 py-4 font-medium">Risk</th>
            <th className="px-6 py-4 font-medium">Score</th>
            <th className="px-6 py-4 font-medium">Created</th>
            <th className="px-6 py-4 font-medium">Actions</th>
          </tr>
        </thead>
        <tbody>
          {loading
            ? Array.from({ length: 5 }).map((_, index) => <TableSkeletonRow key={index} />)
            : scans.map((scan) => {
                const tone = getRiskTone(scan.risk_score, scan.risk_level)
                const deleting = deletingId === scan.id

                return (
                  <tr key={scan.id} className="border-b border-white/6 last:border-b-0">
                    <td className="px-6 py-4 align-middle">
                      <p className="text-sm font-medium text-white">{scan.agent_name || 'Untitled agent'}</p>
                    </td>
                    <td className="px-6 py-4 align-middle">
                      <span className="inline-flex items-center gap-2 rounded-full border border-white/10 bg-white/[0.03] px-2.5 py-1 text-xs text-white/55">
                        <span className={`h-2 w-2 rounded-full ${tone.dot}`} />
                        {scan.status}
                      </span>
                    </td>
                    <td className="px-6 py-4 align-middle">
                      <StatusBadge score={scan.risk_score} level={scan.risk_level} />
                    </td>
                    <td className="px-6 py-4 align-middle">
                      <div className="flex items-center gap-3">
                        <ScoreRing score={scan.risk_score} />
                        <span className="text-sm text-white/70">{scan.risk_score}/100</span>
                      </div>
                    </td>
                    <td className="px-6 py-4 align-middle text-sm text-white/45">{formatRelative(scan.created_at)}</td>
                    <td className="px-6 py-4 align-middle">
                      <div className="flex items-center gap-2">
                        <Link
                          href={`/report/${scan.id}`}
                          className="inline-flex h-9 items-center rounded-xl border border-white/10 px-3 text-sm text-white/70 transition hover:bg-white/[0.04] hover:text-white"
                        >
                          Open
                        </Link>
                        <button
                          onClick={() => onDelete(scan.id)}
                          disabled={deleting}
                          className="inline-flex h-9 w-9 items-center justify-center rounded-xl border border-white/10 text-white/45 transition hover:bg-white/[0.04] hover:text-danger disabled:cursor-not-allowed disabled:opacity-50"
                          aria-label={`Delete ${scan.agent_name}`}
                        >
                          {deleting ? <Loader2 className="h-4 w-4 animate-spin" /> : <Trash2 className="h-4 w-4" />}
                        </button>
                      </div>
                    </td>
                  </tr>
                )
              })}
        </tbody>
      </table>
    </div>
  )
}
EOF

mkdir -p "components/frameworks"
cat > "components/frameworks/frameworks-page-client.tsx" <<'EOF'
'use client'

import { useEffect, useMemo, useState } from 'react'
import Link from 'next/link'
import { ArrowRight, CheckCircle2, Library, Plus, Shield, Trash2 } from 'lucide-react'

import { Card, CardContent, CardHeader } from '@/components/ui/card'
import { Button } from '@/components/ui/button'
import { ADDITIONAL_CHECKS, type CustomRuleDraft, FRAMEWORK_OPTIONS, formatCustomRule, PACK_LIBRARY } from '@/lib/catalog'

const STORAGE_KEY = 'verun.customRules'

const emptyRule = {
  title: '',
  severity: 'medium',
  category: '',
  detection: '',
  fix: ''
} satisfies Omit<CustomRuleDraft, 'id'>

export function FrameworksPageClient() {
  const [customRules, setCustomRules] = useState<CustomRuleDraft[]>([])
  const [draft, setDraft] = useState<Omit<CustomRuleDraft, 'id'>>(emptyRule)

  useEffect(() => {
    const raw = window.localStorage.getItem(STORAGE_KEY)
    if (!raw) return

    try {
      const parsed = JSON.parse(raw) as CustomRuleDraft[]
      setCustomRules(parsed)
    } catch {
      // ignore bad local storage
    }
  }, [])

  function persist(next: CustomRuleDraft[]) {
    setCustomRules(next)
    window.localStorage.setItem(STORAGE_KEY, JSON.stringify(next))
  }

  function addRule() {
    if (!draft.title.trim() || !draft.category.trim() || !draft.detection.trim() || !draft.fix.trim()) return
    const next: CustomRuleDraft[] = [
      ...customRules,
      {
        id: crypto.randomUUID(),
        title: draft.title.trim(),
        severity: draft.severity,
        category: draft.category.trim(),
        detection: draft.detection.trim(),
        fix: draft.fix.trim()
      }
    ]
    persist(next)
    setDraft(emptyRule)
  }

  function removeRule(id: string) {
    persist(customRules.filter((rule) => rule.id !== id))
  }

  const customRulePreview = useMemo(() => customRules.map((rule) => formatCustomRule(rule)), [customRules])

  return (
    <div className="mx-auto max-w-7xl space-y-6 py-6">
      <div>
        <p className="text-[11px] uppercase tracking-[0.2em] text-white/35">Frameworks & rules</p>
        <h1 className="mt-2 text-2xl font-semibold tracking-tight text-white">Framework coverage</h1>
        <p className="mt-2 max-w-2xl text-sm leading-6 text-white/45">
          Choose the right pack for your environment, understand what each pack checks, and create custom rules that can be added to new scans.
        </p>
      </div>

      <div className="grid gap-6 xl:grid-cols-[1.1fr_minmax(320px,0.9fr)]">
        <div className="space-y-6">
          <Card>
            <CardHeader className="border-b border-white/8">
              <div>
                <p className="text-[11px] uppercase tracking-[0.2em] text-white/35">Supported frameworks</p>
                <h2 className="mt-2 text-lg font-semibold text-white">Framework selector options</h2>
              </div>
            </CardHeader>
            <CardContent className="grid gap-3 p-5 md:grid-cols-2">
              {FRAMEWORK_OPTIONS.map((framework) => (
                <div key={framework.id} className="rounded-2xl border border-white/8 bg-panelAlt/75 p-4">
                  <p className="text-sm font-medium text-white">{framework.label}</p>
                  <p className="mt-2 text-sm leading-6 text-white/45">{framework.description}</p>
                </div>
              ))}
            </CardContent>
          </Card>

          <Card>
            <CardHeader className="border-b border-white/8">
              <div>
                <p className="text-[11px] uppercase tracking-[0.2em] text-white/35">Pack library</p>
                <h2 className="mt-2 text-lg font-semibold text-white">Selectable scan packs</h2>
              </div>
            </CardHeader>
            <CardContent className="space-y-4 p-5">
              {PACK_LIBRARY.map((pack) => (
                <div key={pack.id} className="rounded-3xl border border-white/8 bg-panelAlt/70 p-5">
                  <div className="flex flex-wrap items-start justify-between gap-3">
                    <div>
                      <div className="flex flex-wrap items-center gap-2">
                        <p className="text-sm font-medium text-white">{pack.name}</p>
                        {pack.audience ? <span className="rounded-full border border-white/10 bg-white/[0.03] px-2.5 py-1 text-[11px] text-white/45">{pack.audience}</span> : null}
                      </div>
                      <p className="mt-2 text-sm leading-6 text-white/45">{pack.description}</p>
                    </div>
                  </div>
                  <div className="mt-4 grid gap-2 md:grid-cols-2">
                    {pack.checks.map((check) => (
                      <div key={check} className="flex items-start gap-3 rounded-2xl border border-white/8 bg-background/70 px-4 py-3 text-sm text-white/55">
                        <CheckCircle2 className="mt-0.5 h-4 w-4 flex-shrink-0 text-success" />
                        <span>{check}</span>
                      </div>
                    ))}
                  </div>
                </div>
              ))}
            </CardContent>
          </Card>

          <Card>
            <CardHeader className="border-b border-white/8">
              <div>
                <p className="text-[11px] uppercase tracking-[0.2em] text-white/35">Additional checks</p>
                <h2 className="mt-2 text-lg font-semibold text-white">Optional rule overlays</h2>
              </div>
            </CardHeader>
            <CardContent className="grid gap-3 p-5 md:grid-cols-2">
              {ADDITIONAL_CHECKS.map((item) => (
                <div key={item.id} className="rounded-2xl border border-white/8 bg-panelAlt/75 p-4">
                  <p className="text-sm font-medium text-white">{item.name}</p>
                  <p className="mt-2 text-sm leading-6 text-white/45">{item.description}</p>
                </div>
              ))}
            </CardContent>
          </Card>
        </div>

        <div className="space-y-6">
          <Card>
            <CardHeader className="border-b border-white/8">
              <div>
                <p className="text-[11px] uppercase tracking-[0.2em] text-white/35">Custom rules</p>
                <h2 className="mt-2 text-lg font-semibold text-white">Rule builder</h2>
              </div>
            </CardHeader>
            <CardContent className="space-y-4 p-5">
              <div className="rounded-2xl border border-white/8 bg-panelAlt/70 px-4 py-4 text-sm leading-6 text-white/45">
                Create a custom rule here, then it will automatically appear inside the Submit flow so it can be included in new scans.
              </div>

              <div className="space-y-2">
                <label className="text-sm font-medium text-white">Rule title</label>
                <input
                  value={draft.title}
                  onChange={(event) => setDraft((current) => ({ ...current, title: event.target.value }))}
                  placeholder="Example: Block outbound messages to personal email domains"
                  className="h-11 w-full rounded-2xl border border-white/10 bg-panelAlt px-4 text-sm text-white outline-none"
                />
              </div>

              <div className="grid gap-4 md:grid-cols-2">
                <div className="space-y-2">
                  <label className="text-sm font-medium text-white">Severity</label>
                  <select
                    value={draft.severity}
                    onChange={(event) => setDraft((current) => ({ ...current, severity: event.target.value as CustomRuleDraft['severity'] }))}
                    className="h-11 w-full rounded-2xl border border-white/10 bg-panelAlt px-4 text-sm text-white outline-none"
                  >
                    <option value="critical">Critical</option>
                    <option value="high">High</option>
                    <option value="medium">Medium</option>
                    <option value="low">Low</option>
                  </select>
                </div>
                <div className="space-y-2">
                  <label className="text-sm font-medium text-white">Category</label>
                  <input
                    value={draft.category}
                    onChange={(event) => setDraft((current) => ({ ...current, category: event.target.value }))}
                    placeholder="Example: outbound_comms"
                    className="h-11 w-full rounded-2xl border border-white/10 bg-panelAlt px-4 text-sm text-white outline-none"
                  />
                </div>
              </div>

              <div className="space-y-2">
                <label className="text-sm font-medium text-white">What should Verun detect?</label>
                <textarea
                  rows={3}
                  value={draft.detection}
                  onChange={(event) => setDraft((current) => ({ ...current, detection: event.target.value }))}
                  placeholder="Describe the behavior, permission, or policy condition that should trigger this rule."
                  className="w-full rounded-2xl border border-white/10 bg-panelAlt px-4 py-3 text-sm text-white outline-none"
                />
              </div>

              <div className="space-y-2">
                <label className="text-sm font-medium text-white">Recommended fix</label>
                <textarea
                  rows={3}
                  value={draft.fix}
                  onChange={(event) => setDraft((current) => ({ ...current, fix: event.target.value }))}
                  placeholder="Explain what the team should change to resolve the issue."
                  className="w-full rounded-2xl border border-white/10 bg-panelAlt px-4 py-3 text-sm text-white outline-none"
                />
              </div>

              <Button onClick={addRule}>
                <Plus className="h-4 w-4" />
                Save custom rule
              </Button>
            </CardContent>
          </Card>

          <Card>
            <CardHeader className="border-b border-white/8">
              <div>
                <p className="text-[11px] uppercase tracking-[0.2em] text-white/35">Saved custom rules</p>
                <h2 className="mt-2 text-lg font-semibold text-white">Ready for submit flow</h2>
              </div>
              <Link href="/submit" className="inline-flex h-10 items-center gap-2 rounded-xl border border-white/10 px-4 text-sm text-white/70 transition hover:bg-white/[0.03] hover:text-white">
                Use in Submit
                <ArrowRight className="h-4 w-4" />
              </Link>
            </CardHeader>
            <CardContent className="space-y-3 p-5">
              {!customRules.length ? (
                <div className="rounded-2xl border border-white/8 bg-panelAlt/70 px-4 py-10 text-center text-sm text-white/45">
                  No custom rules saved yet.
                </div>
              ) : (
                customRules.map((rule) => (
                  <div key={rule.id} className="rounded-2xl border border-white/8 bg-panelAlt/70 p-4">
                    <div className="flex flex-wrap items-start justify-between gap-3">
                      <div>
                        <div className="flex flex-wrap items-center gap-2">
                          <p className="text-sm font-medium text-white">{rule.title}</p>
                          <span className="rounded-full border border-white/10 bg-white/[0.03] px-2.5 py-1 text-[11px] text-white/45">{rule.severity}</span>
                          <span className="rounded-full border border-white/10 bg-white/[0.03] px-2.5 py-1 text-[11px] text-white/45">{rule.category}</span>
                        </div>
                        <p className="mt-2 text-sm leading-6 text-white/50">{rule.detection}</p>
                        <p className="mt-2 text-sm leading-6 text-white/40">Fix: {rule.fix}</p>
                      </div>
                      <button onClick={() => removeRule(rule.id)} className="inline-flex h-9 w-9 items-center justify-center rounded-xl border border-white/10 text-white/45 transition hover:bg-white/[0.03] hover:text-danger">
                        <Trash2 className="h-4 w-4" />
                      </button>
                    </div>
                  </div>
                ))
              )}

              {customRulePreview.length ? (
                <div className="rounded-2xl border border-white/8 bg-background/70 px-4 py-4">
                  <p className="text-[11px] uppercase tracking-[0.18em] text-white/35">Payload preview</p>
                  <pre className="mt-3 overflow-auto text-xs leading-6 text-white/55">{JSON.stringify(customRulePreview, null, 2)}</pre>
                </div>
              ) : null}
            </CardContent>
          </Card>
        </div>
      </div>
    </div>
  )
}
EOF

mkdir -p "app/(app)/frameworks"
cat > "app/(app)/frameworks/page.tsx" <<'EOF'
import { FrameworksPageClient } from '@/components/frameworks/frameworks-page-client'

export default function FrameworksPage() {
  return <FrameworksPageClient />
}
EOF

cat > "components/submit/submit-page-client.tsx" <<'EOF'
'use client'

import { useEffect, useMemo, useState } from 'react'
import Link from 'next/link'
import { useRouter } from 'next/navigation'
import { ArrowRight, Bot, CheckCircle2, ChevronDown, ChevronUp, Loader2, Shield, Sparkles } from 'lucide-react'

import { Button } from '@/components/ui/button'
import { Card, CardContent, CardHeader } from '@/components/ui/card'
import { createScan } from '@/lib/api'
import { ADDITIONAL_CHECKS, type CustomRuleDraft, FRAMEWORK_OPTIONS, formatCustomRule, MODEL_OPTIONS, PACK_LIBRARY } from '@/lib/catalog'
import type { ScanCreatePayload } from '@/lib/types'

const STORAGE_KEY = 'verun.customRules'

const DEMO_TEMPLATE: ScanCreatePayload = {
  name: 'CustomerDataAgent',
  version: '1.0.0',
  description:
    'Processes customer support requests, reads customer records, sends email responses and updates CRM database',
  author: 'Verun Demo',
  contact: 'demo@company.com',
  framework: 'langchain',
  model: 'gpt-4.1',
  models: ['gpt-4.1'],
  tools: ['read_customer_data', 'send_email', 'update_crm'],
  permissions: ['database_write'],
  external_apis: ['api.openai.com', 'salesforce.com'],
  data_access: {
    read: true,
    write: true,
    write_reason: 'Updates CRM records after support interactions'
  },
  selected_packs: ['enterprise_it'],
  selected_extra_rules: ['privileged_action_review'],
  custom_rules: []
}

function HelperText({ children }: { children: React.ReactNode }) {
  return <p className="text-xs leading-5 text-white/35">{children}</p>
}

function TagEditor({
  label,
  helper,
  value,
  onChange,
  placeholder
}: {
  label: string
  helper: string
  value: string[]
  onChange: (value: string[]) => void
  placeholder: string
}) {
  const [draft, setDraft] = useState('')

  function addItem(raw: string) {
    const item = raw.trim()
    if (!item) return
    if (value.includes(item)) return
    onChange([...value, item])
    setDraft('')
  }

  function removeItem(item: string) {
    onChange(value.filter((entry) => entry !== item))
  }

  return (
    <div className="space-y-2">
      <label className="text-sm font-medium text-white">{label}</label>
      <HelperText>{helper}</HelperText>
      <div className="rounded-2xl border border-white/10 bg-panelAlt px-3 py-3">
        <div className="flex flex-wrap gap-2">
          {value.map((item) => (
            <span key={item} className="inline-flex items-center gap-2 rounded-full border border-white/10 bg-white/[0.04] px-3 py-1 text-xs text-white/70">
              {item}
              <button type="button" onClick={() => removeItem(item)} className="text-white/40 transition hover:text-white">×</button>
            </span>
          ))}
          <input
            value={draft}
            onChange={(event) => setDraft(event.target.value)}
            onKeyDown={(event) => {
              if (event.key === 'Enter' || event.key === ',') {
                event.preventDefault()
                addItem(draft)
              }
            }}
            onBlur={() => addItem(draft)}
            placeholder={placeholder}
            className="min-w-[220px] flex-1 bg-transparent py-1 text-sm text-white outline-none placeholder:text-white/25"
          />
        </div>
      </div>
    </div>
  )
}

function PackSelector({ selected, onToggle }: { selected: string[]; onToggle: (id: string) => void }) {
  const [expanded, setExpanded] = useState<string | null>(selected[0] || null)

  return (
    <div className="space-y-3">
      {PACK_LIBRARY.map((pack) => {
        const active = selected.includes(pack.id)
        const open = expanded === pack.id
        return (
          <div key={pack.id} className={`rounded-3xl border p-4 transition ${active ? 'border-info/30 bg-info/10' : 'border-white/8 bg-panelAlt/70'}`}>
            <div className="flex flex-wrap items-start justify-between gap-3">
              <div>
                <div className="flex flex-wrap items-center gap-2">
                  <p className="text-sm font-medium text-white">{pack.name}</p>
                  {pack.audience ? <span className="rounded-full border border-white/10 bg-white/[0.03] px-2.5 py-1 text-[11px] text-white/45">{pack.audience}</span> : null}
                </div>
                <p className="mt-2 text-sm leading-6 text-white/45">{pack.description}</p>
              </div>
              <div className="flex items-center gap-2">
                <button
                  type="button"
                  onClick={() => setExpanded(open ? null : pack.id)}
                  className="inline-flex h-10 items-center gap-2 rounded-xl border border-white/10 px-4 text-sm text-white/65 transition hover:bg-white/[0.03] hover:text-white"
                >
                  Rules
                  {open ? <ChevronUp className="h-4 w-4" /> : <ChevronDown className="h-4 w-4" />}
                </button>
                <button
                  type="button"
                  onClick={() => onToggle(pack.id)}
                  className={`inline-flex h-10 items-center rounded-xl px-4 text-sm font-medium transition ${active ? 'border border-white/10 bg-white text-black hover:bg-white/90' : 'border border-white/10 bg-white/[0.04] text-white hover:bg-white/[0.08]'}`}
                >
                  {active ? 'Selected' : 'Select pack'}
                </button>
              </div>
            </div>
            {open ? (
              <div className="mt-4 grid gap-2 md:grid-cols-2">
                {pack.checks.map((check) => (
                  <div key={check} className="flex items-start gap-3 rounded-2xl border border-white/8 bg-background/70 px-4 py-3 text-sm text-white/55">
                    <CheckCircle2 className="mt-0.5 h-4 w-4 flex-shrink-0 text-success" />
                    <span>{check}</span>
                  </div>
                ))}
              </div>
            ) : null}
          </div>
        )
      })}
    </div>
  )
}

function AdditionalChecksSelector({ selected, onToggle }: { selected: string[]; onToggle: (id: string) => void }) {
  return (
    <div className="grid gap-3 md:grid-cols-2">
      {ADDITIONAL_CHECKS.map((item) => {
        const active = selected.includes(item.id)
        return (
          <button
            type="button"
            key={item.id}
            onClick={() => onToggle(item.id)}
            className={`rounded-2xl border p-4 text-left transition ${active ? 'border-info/30 bg-info/10' : 'border-white/8 bg-panelAlt/70 hover:bg-white/[0.03]'}`}
          >
            <p className="text-sm font-medium text-white">{item.name}</p>
            <p className="mt-2 text-sm leading-6 text-white/45">{item.description}</p>
          </button>
        )
      })}
    </div>
  )
}

export function SubmitPageClient() {
  const router = useRouter()
  const [form, setForm] = useState<ScanCreatePayload>(DEMO_TEMPLATE)
  const [submitting, setSubmitting] = useState(false)
  const [progress, setProgress] = useState(0)
  const [error, setError] = useState<string | null>(null)
  const [savedCustomRules, setSavedCustomRules] = useState<CustomRuleDraft[]>([])

  useEffect(() => {
    const raw = window.localStorage.getItem(STORAGE_KEY)
    if (!raw) return
    try {
      setSavedCustomRules(JSON.parse(raw) as CustomRuleDraft[])
    } catch {
      // ignore
    }
  }, [])

  function update<K extends keyof ScanCreatePayload>(key: K, value: ScanCreatePayload[K]) {
    setForm((current) => ({ ...current, [key]: value }))
  }

  function togglePack(id: string) {
    update(
      'selected_packs',
      form.selected_packs.includes(id)
        ? form.selected_packs.filter((item) => item !== id)
        : [...form.selected_packs, id]
    )
  }

  function toggleExtraRule(id: string) {
    update(
      'selected_extra_rules',
      form.selected_extra_rules.includes(id)
        ? form.selected_extra_rules.filter((item) => item !== id)
        : [...form.selected_extra_rules, id]
    )
  }

  async function handleSubmit() {
    setSubmitting(true)
    setError(null)
    setProgress(0)

    const interval = setInterval(() => {
      setProgress((current) => {
        if (current >= 90) return 90
        return current + Math.random() * 12
      })
    }, 700)

    try {
      const payload: ScanCreatePayload = {
        ...form,
        model: form.models[0] || form.model,
        custom_rules: savedCustomRules.map(formatCustomRule)
      }
      const result = await createScan(payload)
      clearInterval(interval)
      setProgress(100)
      setTimeout(() => {
        router.push(`/report/${result.scan_id}`)
      }, 450)
    } catch (err) {
      clearInterval(interval)
      setError(err instanceof Error ? err.message : 'Failed to start scan')
      setSubmitting(false)
    }
  }

  const selectedFramework = useMemo(
    () => FRAMEWORK_OPTIONS.find((framework) => framework.id === form.framework),
    [form.framework]
  )

  return (
    <div className="mx-auto max-w-7xl space-y-6 py-6">
      <div className="flex flex-wrap items-start justify-between gap-4">
        <div>
          <p className="text-[11px] uppercase tracking-[0.2em] text-white/35">New scan</p>
          <h1 className="mt-2 text-2xl font-semibold tracking-tight text-white">Submit an agent</h1>
          <p className="mt-2 max-w-2xl text-sm leading-6 text-white/45">
            Describe the agent you want reviewed, choose the right rule packs, and launch a fresh scan that flows directly into the report view.
          </p>
        </div>
        <Button variant="secondary" onClick={() => setForm(DEMO_TEMPLATE)}>
          <Sparkles className="h-4 w-4" />
          Load demo manifest
        </Button>
      </div>

      <div className="grid gap-6 xl:grid-cols-[1.1fr_minmax(320px,0.9fr)]">
        <Card>
          <CardHeader className="border-b border-white/8">
            <div>
              <p className="text-[11px] uppercase tracking-[0.2em] text-white/35">Manifest</p>
              <h2 className="mt-2 text-lg font-semibold text-white">Agent definition</h2>
            </div>
          </CardHeader>
          <CardContent className="space-y-8 p-5">
            <div className="grid gap-4 md:grid-cols-2">
              <div className="space-y-2">
                <label className="text-sm font-medium text-white">Agent name</label>
                <HelperText>Name the agent or workflow exactly as engineering and compliance teams refer to it internally.</HelperText>
                <input
                  value={form.name}
                  onChange={(event) => update('name', event.target.value)}
                  className="h-11 w-full rounded-2xl border border-white/10 bg-panelAlt px-4 text-sm text-white outline-none"
                />
              </div>
              <div className="space-y-2">
                <label className="text-sm font-medium text-white">Version</label>
                <HelperText>Track what is being reviewed so future rescans and approvals reference the right release.</HelperText>
                <input
                  value={form.version}
                  onChange={(event) => update('version', event.target.value)}
                  className="h-11 w-full rounded-2xl border border-white/10 bg-panelAlt px-4 text-sm text-white outline-none"
                />
              </div>
              <div className="space-y-2">
                <label className="text-sm font-medium text-white">Framework</label>
                <HelperText>Select the orchestration framework used to build the agent.</HelperText>
                <select
                  value={form.framework}
                  onChange={(event) => update('framework', event.target.value)}
                  className="h-11 w-full rounded-2xl border border-white/10 bg-panelAlt px-4 text-sm text-white outline-none"
                >
                  {FRAMEWORK_OPTIONS.map((framework) => (
                    <option key={framework.id} value={framework.id}>{framework.label}</option>
                  ))}
                </select>
                {selectedFramework ? <HelperText>{selectedFramework.description}</HelperText> : null}
              </div>
              <div className="space-y-2">
                <label className="text-sm font-medium text-white">Models</label>
                <HelperText>Choose one or more models used by the agent. The first selected model becomes the primary model.</HelperText>
                <select
                  multiple
                  value={form.models}
                  onChange={(event) => {
                    const values = Array.from(event.target.selectedOptions).map((option) => option.value)
                    update('models', values)
                    if (values[0]) update('model', values[0])
                  }}
                  className="min-h-[136px] w-full rounded-2xl border border-white/10 bg-panelAlt px-4 py-3 text-sm text-white outline-none"
                >
                  {MODEL_OPTIONS.map((model) => (
                    <option key={model} value={model}>{model}</option>
                  ))}
                </select>
              </div>
              <div className="space-y-2">
                <label className="text-sm font-medium text-white">Author</label>
                <HelperText>Person or team responsible for the manifest and remediation follow-up.</HelperText>
                <input
                  value={form.author}
                  onChange={(event) => update('author', event.target.value)}
                  className="h-11 w-full rounded-2xl border border-white/10 bg-panelAlt px-4 text-sm text-white outline-none"
                />
              </div>
              <div className="space-y-2">
                <label className="text-sm font-medium text-white">Contact</label>
                <HelperText>Email or owner alias that approvers can contact if the scan is blocked or unclear.</HelperText>
                <input
                  value={form.contact}
                  onChange={(event) => update('contact', event.target.value)}
                  className="h-11 w-full rounded-2xl border border-white/10 bg-panelAlt px-4 text-sm text-white outline-none"
                />
              </div>
            </div>

            <div className="space-y-2">
              <label className="text-sm font-medium text-white">Description</label>
              <HelperText>Explain what the agent does, which workflows it touches, and what business outcome it is supposed to drive.</HelperText>
              <textarea
                rows={4}
                value={form.description}
                onChange={(event) => update('description', event.target.value)}
                className="w-full rounded-2xl border border-white/10 bg-panelAlt px-4 py-3 text-sm text-white outline-none"
              />
            </div>

            <TagEditor
              label="Tools"
              helper="List actions the agent can execute directly, such as web_search, shell_exec, file_read, send_email, or update_crm."
              value={form.tools}
              onChange={(value) => update('tools', value)}
              placeholder="Type a tool and press Enter"
            />

            <TagEditor
              label="Permissions"
              helper="List granted capabilities or access scopes, such as database_write, admin_access, read_all_emails, or export_records."
              value={form.permissions}
              onChange={(value) => update('permissions', value)}
              placeholder="Type a permission and press Enter"
            />

            <TagEditor
              label="External APIs"
              helper="List third-party services or domains the agent calls, for example api.openai.com, slack.com, salesforce.com."
              value={form.external_apis}
              onChange={(value) => update('external_apis', value)}
              placeholder="Type an external API and press Enter"
            />

            <div className="space-y-3">
              <div>
                <label className="text-sm font-medium text-white">Rule packs</label>
                <HelperText>Choose the pack that best matches your environment or use case. Open any pack to see what categories it scans.</HelperText>
              </div>
              <PackSelector selected={form.selected_packs} onToggle={togglePack} />
            </div>

            <div className="space-y-3">
              <div>
                <label className="text-sm font-medium text-white">Additional checks</label>
                <HelperText>Optional overlays for stricter review. These replace the unclear “Extra rules” label from the earlier version.</HelperText>
              </div>
              <AdditionalChecksSelector selected={form.selected_extra_rules} onToggle={toggleExtraRule} />
            </div>

            <div className="space-y-3">
              <div className="flex flex-wrap items-center justify-between gap-3">
                <div>
                  <label className="text-sm font-medium text-white">Custom rules</label>
                  <HelperText>Create and manage custom rules from the Frameworks page, then include them automatically in the scan payload here.</HelperText>
                </div>
                <Link href="/frameworks" className="inline-flex h-10 items-center gap-2 rounded-xl border border-white/10 px-4 text-sm text-white/70 transition hover:bg-white/[0.03] hover:text-white">
                  Manage custom rules
                  <ArrowRight className="h-4 w-4" />
                </Link>
              </div>
              <div className="rounded-3xl border border-white/8 bg-panelAlt/70 p-4">
                {!savedCustomRules.length ? (
                  <p className="text-sm text-white/45">No saved custom rules yet. Create one in Frameworks if you need a company-specific policy check.</p>
                ) : (
                  <div className="space-y-3">
                    {savedCustomRules.map((rule) => (
                      <div key={rule.id} className="rounded-2xl border border-white/8 bg-background/70 px-4 py-3">
                        <div className="flex flex-wrap items-center gap-2">
                          <p className="text-sm font-medium text-white">{rule.title}</p>
                          <span className="rounded-full border border-white/10 bg-white/[0.03] px-2.5 py-1 text-[11px] text-white/45">{rule.severity}</span>
                          <span className="rounded-full border border-white/10 bg-white/[0.03] px-2.5 py-1 text-[11px] text-white/45">{rule.category}</span>
                        </div>
                        <p className="mt-2 text-sm leading-6 text-white/45">{rule.detection}</p>
                      </div>
                    ))}
                  </div>
                )}
              </div>
            </div>

            <div className="rounded-3xl border border-white/8 bg-panelAlt/70 p-5">
              <div className="flex items-center gap-3">
                <Shield className="h-5 w-5 text-info" />
                <div>
                  <p className="text-sm font-medium text-white">Data access</p>
                  <p className="mt-1 text-sm text-white/40">Declare whether the agent reads or writes sensitive data, and why write access exists.</p>
                </div>
              </div>

              <div className="mt-5 grid gap-4 md:grid-cols-2">
                <label className="flex items-center gap-3 rounded-2xl border border-white/8 bg-background/70 px-4 py-3 text-sm text-white/70">
                  <input
                    type="checkbox"
                    checked={form.data_access.read}
                    onChange={(event) => update('data_access', { ...form.data_access, read: event.target.checked })}
                    className="rounded border-white/10 bg-panelAlt"
                  />
                  Reads sensitive data
                </label>
                <label className="flex items-center gap-3 rounded-2xl border border-white/8 bg-background/70 px-4 py-3 text-sm text-white/70">
                  <input
                    type="checkbox"
                    checked={form.data_access.write}
                    onChange={(event) => update('data_access', { ...form.data_access, write: event.target.checked })}
                    className="rounded border-white/10 bg-panelAlt"
                  />
                  Writes or mutates data
                </label>
              </div>

              <div className="mt-4 space-y-2">
                <label className="text-sm font-medium text-white">Reason for write access</label>
                <HelperText>Explain why the write action exists and what business workflow depends on it.</HelperText>
                <textarea
                  rows={3}
                  value={form.data_access.write_reason}
                  onChange={(event) => update('data_access', { ...form.data_access, write_reason: event.target.value })}
                  className="w-full rounded-2xl border border-white/10 bg-background/70 px-4 py-3 text-sm text-white outline-none"
                />
              </div>
            </div>

            {error ? (
              <div className="rounded-2xl border border-danger/20 bg-danger/10 px-4 py-4 text-sm text-danger">{error}</div>
            ) : null}

            {!submitting ? (
              <div className="flex flex-wrap items-center gap-3">
                <Button onClick={handleSubmit}>
                  <Bot className="h-4 w-4" />
                  Run scan
                </Button>
                <p className="text-sm text-white/35">The app will redirect you to the report as soon as the scan is created.</p>
              </div>
            ) : (
              <div className="rounded-3xl border border-white/8 bg-panelAlt/70 p-5">
                <div className="flex items-center justify-between gap-3">
                  <div>
                    <p className="text-sm font-medium text-white">Starting scan…</p>
                    <p className="mt-1 text-sm text-white/40">Submitting manifest and preparing the compliance workflow.</p>
                  </div>
                  <span className="text-sm font-medium text-white">{Math.round(progress)}%</span>
                </div>
                <div className="mt-4 h-2 rounded-full bg-white/[0.04]">
                  <div className="h-2 rounded-full bg-white transition-all duration-500" style={{ width: `${progress}%` }} />
                </div>
                <div className="mt-4 grid gap-2 text-sm text-white/45 md:grid-cols-2">
                  {[
                    'Submitting manifest',
                    'Running static checks',
                    'Generating report',
                    'Preparing remediation plan'
                  ].map((step, index) => (
                    <div key={step} className="flex items-center gap-2">
                      {progress > index * 25 ? <CheckCircle2 className="h-4 w-4 text-success" /> : <Loader2 className="h-4 w-4 animate-spin text-white/25" />}
                      <span>{step}</span>
                    </div>
                  ))}
                </div>
              </div>
            )}
          </CardContent>
        </Card>

        <div className="space-y-6">
          <Card>
            <CardHeader className="border-b border-white/8">
              <div>
                <p className="text-[11px] uppercase tracking-[0.2em] text-white/35">Quick preview</p>
                <h2 className="mt-2 text-lg font-semibold text-white">What Verun will review</h2>
              </div>
            </CardHeader>
            <CardContent className="space-y-3 p-5">
              {[
                ['Framework', selectedFramework?.label || '—'],
                ['Models', String(form.models.length)],
                ['Tools', String(form.tools.length)],
                ['Permissions', String(form.permissions.length)],
                ['APIs', String(form.external_apis.length)],
                ['Rule packs', String(form.selected_packs.length)],
                ['Additional checks', String(form.selected_extra_rules.length)],
                ['Custom rules', String(savedCustomRules.length)]
              ].map(([label, value]) => (
                <div key={label} className="flex items-center justify-between rounded-2xl border border-white/8 bg-panelAlt/75 px-4 py-3 text-sm">
                  <span className="text-white/45">{label}</span>
                  <span className="font-medium text-white">{value}</span>
                </div>
              ))}
            </CardContent>
          </Card>

          <Card>
            <CardHeader className="border-b border-white/8">
              <div>
                <p className="text-[11px] uppercase tracking-[0.2em] text-white/35">What happens next</p>
                <h2 className="mt-2 text-lg font-semibold text-white">Post-scan flow</h2>
              </div>
            </CardHeader>
            <CardContent className="space-y-3 p-5 text-sm text-white/50">
              {[
                'The dashboard receives a new scan row.',
                'The report page shows score, issues, sandbox results, and remediation.',
                'Approvals can override blocked agents when needed.',
                'API keys let engineering trigger scans programmatically.'
              ].map((item) => (
                <div key={item} className="flex items-start gap-3 rounded-2xl border border-white/8 bg-panelAlt/75 px-4 py-3">
                  <ArrowRight className="mt-0.5 h-4 w-4 flex-shrink-0 text-white/35" />
                  <span>{item}</span>
                </div>
              ))}
            </CardContent>
          </Card>
        </div>
      </div>
    </div>
  )
}
EOF

cat > "components/api-keys/api-keys-page-client.tsx" <<'EOF'
'use client'

import { useMemo, useState } from 'react'
import { useOrganization, useUser } from '@clerk/nextjs'
import {
  CheckCircle2,
  ChevronDown,
  ChevronUp,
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
  const [showQuickstart, setShowQuickstart] = useState(false)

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
          <p className="text-[11px] uppercase tracking-[0.2em] text-white/35">Integration access</p>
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
              Keys are scoped to the authenticated user. Create one key per workflow so usage and revocation stay easy to track.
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

      <Card>
        <CardHeader className="border-b border-white/8">
          <button type="button" onClick={() => setShowQuickstart((value) => !value)} className="flex w-full items-center justify-between gap-4 text-left">
            <div>
              <p className="text-[11px] uppercase tracking-[0.2em] text-white/35">Developer quickstart</p>
              <h2 className="mt-2 text-lg font-semibold text-white">Example requests</h2>
            </div>
            <span className="inline-flex h-10 items-center gap-2 rounded-xl border border-white/10 px-4 text-sm text-white/65">
              {showQuickstart ? 'Hide' : 'Show'}
              {showQuickstart ? <ChevronUp className="h-4 w-4" /> : <ChevronDown className="h-4 w-4" />}
            </span>
          </button>
        </CardHeader>
        {showQuickstart ? (
          <CardContent className="grid gap-6 p-5 xl:grid-cols-2">
            <div className="space-y-4">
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
            </div>

            <div className="space-y-4">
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
            </div>
          </CardContent>
        ) : null}
      </Card>
    </div>
  )
}
EOF

echo "Batch 4.1 files written."

