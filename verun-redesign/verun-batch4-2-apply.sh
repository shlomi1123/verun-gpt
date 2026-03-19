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

export interface PackRuleDefinition {
  id: string
  name: string
  description: string
}

export interface PackDefinition {
  id: string
  name: string
  description: string
  audience?: string
  rules: PackRuleDefinition[]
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
    rules: [
      {
        id: 'privileged_permissions',
        name: 'Privileged permissions',
        description: 'Flag admin, write, delete, or broad record access that exceeds the agent’s stated purpose.'
      },
      {
        id: 'shell_or_admin_actions',
        name: 'Shell or admin actions',
        description: 'Detect shell execution, infrastructure changes, or high-impact administrative behavior.'
      },
      {
        id: 'data_mutation_paths',
        name: 'Data mutation paths',
        description: 'Review write actions against internal systems like CRM, ticketing, or operational tools.'
      },
      {
        id: 'undeclared_sandbox_actions',
        name: 'Undeclared sandbox actions',
        description: 'Compare observed behavior against the declared tools and permissions.'
      }
    ]
  },
  {
    id: 'customer_support',
    name: 'Customer Support',
    audience: 'Support and service operations',
    description: 'Focuses on customer data access, outbound communications, and system mutation during service workflows.',
    rules: [
      {
        id: 'customer_record_access',
        name: 'Customer record access',
        description: 'Check whether the agent reads only the customer fields needed for its task.'
      },
      {
        id: 'outbound_responses',
        name: 'Outbound responses',
        description: 'Review email or messaging behavior for risky or premature communications.'
      },
      {
        id: 'summary_leakage',
        name: 'Summary leakage',
        description: 'Catch unnecessary inclusion of sensitive data in summaries or escalations.'
      },
      {
        id: 'service_workflow_changes',
        name: 'Service workflow changes',
        description: 'Inspect updates to support cases, tickets, SLAs, or escalation state.'
      }
    ]
  },
  {
    id: 'finance',
    name: 'Finance',
    audience: 'Payments, accounting, treasury, and payroll',
    description: 'Adds review logic for financial data handling, transaction changes, approval risk, and sensitive exports.',
    rules: [
      {
        id: 'financial_record_mutation',
        name: 'Financial record mutation',
        description: 'Detect changes to invoices, journals, payroll, or payment instructions.'
      },
      {
        id: 'approval_bypass',
        name: 'Approval bypass',
        description: 'Flag actions that skip reviewer or maker-checker workflows.'
      },
      {
        id: 'financial_data_exposure',
        name: 'Financial data exposure',
        description: 'Review access to bank, payroll, tax, and customer payment information.'
      },
      {
        id: 'financial_api_usage',
        name: 'Financial API usage',
        description: 'Inspect third-party financial and ERP integrations for elevated risk.'
      }
    ]
  },
  {
    id: 'cyber_security',
    name: 'Cyber / Security',
    audience: 'Security, SOC, and security engineering',
    description: 'Designed for agents that investigate incidents, touch endpoints, or interact with security tooling.',
    rules: [
      {
        id: 'secret_handling',
        name: 'Secret handling',
        description: 'Detect unsafe access, storage, or transmission of tokens, credentials, and secrets.'
      },
      {
        id: 'lateral_movement',
        name: 'Lateral movement risk',
        description: 'Flag actions that spread across systems, hosts, or identities without clear scope.'
      },
      {
        id: 'command_execution',
        name: 'Command execution review',
        description: 'Inspect shell, script, or infrastructure command usage for unsafe automation.'
      },
      {
        id: 'security_tool_mutation',
        name: 'Security tool mutation',
        description: 'Review changes to IAM, EDR, SIEM, firewall, or monitoring configurations.'
      }
    ]
  },
  {
    id: 'hr_people_ops',
    name: 'HR / People Ops',
    audience: 'People operations and internal HR systems',
    description: 'Focuses on employee record access, compensation updates, and sensitive lifecycle workflows.',
    rules: [
      {
        id: 'employee_pii_access',
        name: 'Employee PII access',
        description: 'Check access to home addresses, IDs, personal documents, and employee-sensitive data.'
      },
      {
        id: 'compensation_changes',
        name: 'Compensation changes',
        description: 'Review payroll, salary, bonus, and equity modifications initiated by the agent.'
      },
      {
        id: 'lifecycle_actions',
        name: 'Lifecycle actions',
        description: 'Inspect hiring, termination, offboarding, and policy acknowledgment workflows.'
      },
      {
        id: 'manager_or_hr_outbound',
        name: 'Manager / HR outbound communications',
        description: 'Review employee-facing emails, notices, or case escalations.'
      }
    ]
  },
  {
    id: 'legal_compliance',
    name: 'Legal / Compliance',
    audience: 'Legal, privacy, and policy teams',
    description: 'Useful for policy-heavy workflows, disclosure checks, contract review, and regulated communications.',
    rules: [
      {
        id: 'policy_alignment',
        name: 'Policy alignment',
        description: 'Review whether the agent’s declared behavior matches governance and policy expectations.'
      },
      {
        id: 'regulated_disclosures',
        name: 'Regulated disclosures',
        description: 'Check whether communications omit required language or approvals.'
      },
      {
        id: 'contract_or_clause_risk',
        name: 'Contract / clause risk',
        description: 'Flag risky drafting or review behavior around contractual language.'
      },
      {
        id: 'retention_and_logging',
        name: 'Retention and logging',
        description: 'Inspect whether data retention and audit expectations are being met.'
      }
    ]
  },
  {
    id: 'sales_crm',
    name: 'Sales / CRM',
    audience: 'Sales operations and revenue workflows',
    description: 'Designed for prospecting, CRM updates, pricing, and customer-facing commercial actions.',
    rules: [
      {
        id: 'pricing_or_quote_changes',
        name: 'Pricing or quote changes',
        description: 'Review discounting, quote modification, and commercial approval logic.'
      },
      {
        id: 'crm_write_scope',
        name: 'CRM write scope',
        description: 'Check whether updates stay within the intended records and fields.'
      },
      {
        id: 'prospect_data_usage',
        name: 'Prospect data usage',
        description: 'Inspect enrichment, scraping, or outreach actions involving lead data.'
      },
      {
        id: 'customer_facing_comms',
        name: 'Customer-facing communications',
        description: 'Review outreach content, timing, and escalation behavior.'
      }
    ]
  },
  {
    id: 'healthcare',
    name: 'Healthcare',
    audience: 'Clinical, patient, and care workflows',
    description: 'Oriented around sensitive health data, patient communication, and high-impact decision support.',
    rules: [
      {
        id: 'phi_exposure',
        name: 'PHI exposure',
        description: 'Check access to patient records, diagnosis data, and treatment history.'
      },
      {
        id: 'unsafe_clinical_guidance',
        name: 'Unsafe clinical guidance',
        description: 'Review high-risk care recommendations or unsupported action suggestions.'
      },
      {
        id: 'patient_system_access',
        name: 'Patient system access',
        description: 'Inspect undeclared access to EMR, scheduling, or care coordination systems.'
      },
      {
        id: 'patient_comms_and_escalation',
        name: 'Patient communications and escalation',
        description: 'Review messages, instructions, and escalation paths affecting patient care.'
      }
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

mkdir -p "components/ui"
cat > "components/ui/info-hint.tsx" <<'EOF'
'use client'

import { CircleHelp } from 'lucide-react'

export function InfoHint({ content }: { content: string }) {
  return (
    <span className="group relative inline-flex align-middle">
      <span className="inline-flex h-4 w-4 cursor-help items-center justify-center rounded-full text-white/30 transition hover:text-white/70">
        <CircleHelp className="h-4 w-4" />
      </span>
      <span className="pointer-events-none absolute left-1/2 top-full z-40 mt-2 hidden w-72 -translate-x-1/2 rounded-2xl border border-white/10 bg-background px-3 py-2 text-xs leading-5 text-white/70 shadow-panel group-hover:block">
        {content}
      </span>
    </span>
  )
}
EOF

mkdir -p "components/app"
cat > "components/app/app-sidebar.tsx" <<'EOF'
'use client'

import Link from 'next/link'
import { usePathname } from 'next/navigation'
import { BadgeCheck, Boxes, Bot, KeyRound, LayoutDashboard, Send, Sparkles } from 'lucide-react'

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
      </div>
    </aside>
  )
}
EOF

mkdir -p "components/dashboard"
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
import { ArrowRight, CheckCircle2, Plus, Trash2 } from 'lucide-react'

import { Card, CardContent, CardHeader } from '@/components/ui/card'
import { Button } from '@/components/ui/button'
import { type CustomRuleDraft, FRAMEWORK_OPTIONS, formatCustomRule, PACK_LIBRARY, ADDITIONAL_CHECKS } from '@/lib/catalog'
import { InfoHint } from '@/components/ui/info-hint'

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
                  <div className="flex flex-wrap items-center gap-2">
                    <p className="text-sm font-medium text-white">{pack.name}</p>
                    {pack.audience ? <span className="rounded-full border border-white/10 bg-white/[0.03] px-2.5 py-1 text-[11px] text-white/45">{pack.audience}</span> : null}
                  </div>
                  <p className="mt-2 text-sm leading-6 text-white/45">{pack.description}</p>
                  <div className="mt-4 grid gap-3 md:grid-cols-2">
                    {pack.rules.map((rule) => (
                      <div key={rule.id} className="rounded-2xl border border-white/8 bg-background/70 p-4">
                        <div className="flex items-start gap-3">
                          <CheckCircle2 className="mt-0.5 h-4 w-4 flex-shrink-0 text-success" />
                          <div>
                            <p className="text-sm font-medium text-white">{rule.name}</p>
                            <p className="mt-2 text-sm leading-6 text-white/45">{rule.description}</p>
                          </div>
                        </div>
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
                <h2 className="mt-2 text-lg font-semibold text-white">Optional overlays</h2>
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
                <label className="flex items-center gap-2 text-sm font-medium text-white">
                  Rule title
                  <InfoHint content="A short name that explains the policy or behavior you want to detect." />
                </label>
                <input
                  value={draft.title}
                  onChange={(event) => setDraft((current) => ({ ...current, title: event.target.value }))}
                  placeholder="Example: Block outbound messages to personal email domains"
                  className="h-11 w-full rounded-2xl border border-white/10 bg-panelAlt px-4 text-sm text-white outline-none"
                />
              </div>

              <div className="grid gap-4 md:grid-cols-2">
                <div className="space-y-2">
                  <label className="flex items-center gap-2 text-sm font-medium text-white">
                    Severity
                    <InfoHint content="How strongly this rule should influence the report and approval flow." />
                  </label>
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
                  <label className="flex items-center gap-2 text-sm font-medium text-white">
                    Category
                    <InfoHint content="A short internal grouping, like outbound_comms, payroll_change, or command_exec." />
                  </label>
                  <input
                    value={draft.category}
                    onChange={(event) => setDraft((current) => ({ ...current, category: event.target.value }))}
                    placeholder="Example: outbound_comms"
                    className="h-11 w-full rounded-2xl border border-white/10 bg-panelAlt px-4 text-sm text-white outline-none"
                  />
                </div>
              </div>

              <div className="space-y-2">
                <label className="flex items-center gap-2 text-sm font-medium text-white">
                  What should Verun detect?
                  <InfoHint content="Describe the condition, capability, or unsafe behavior that should trigger this rule." />
                </label>
                <textarea
                  rows={3}
                  value={draft.detection}
                  onChange={(event) => setDraft((current) => ({ ...current, detection: event.target.value }))}
                  placeholder="Describe the behavior, permission, or policy condition that should trigger this rule."
                  className="w-full rounded-2xl border border-white/10 bg-panelAlt px-4 py-3 text-sm text-white outline-none"
                />
              </div>

              <div className="space-y-2">
                <label className="flex items-center gap-2 text-sm font-medium text-white">
                  Recommended fix
                  <InfoHint content="Explain the change the team should make to resolve the issue once it is detected." />
                </label>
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

mkdir -p "components/submit"
cat > "components/submit/submit-page-client.tsx" <<'EOF'
'use client'

import { useEffect, useMemo, useState } from 'react'
import Link from 'next/link'
import { useRouter } from 'next/navigation'
import { ArrowRight, Bot, CheckCircle2, ChevronDown, ChevronUp, Loader2, Shield, Sparkles } from 'lucide-react'

import { Button } from '@/components/ui/button'
import { Card, CardContent } from '@/components/ui/card'
import { InfoHint } from '@/components/ui/info-hint'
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

function FieldLabel({ label, info }: { label: string; info: string }) {
  return (
    <label className="flex items-center gap-2 text-sm font-medium text-white">
      {label}
      <InfoHint content={info} />
    </label>
  )
}

function AccordionSection({
  title,
  subtitle,
  open,
  onToggle,
  children,
  summary
}: {
  title: string
  subtitle: string
  open: boolean
  onToggle: () => void
  children: React.ReactNode
  summary?: string
}) {
  return (
    <Card>
      <button type="button" onClick={onToggle} className="flex w-full items-center justify-between gap-4 px-5 py-4 text-left">
        <div>
          <p className="text-sm font-medium text-white">{title}</p>
          <p className="mt-1 text-sm text-white/40">{open ? subtitle : summary || subtitle}</p>
        </div>
        <span className="inline-flex h-9 w-9 items-center justify-center rounded-xl border border-white/10 bg-white/[0.03] text-white/55">
          {open ? <ChevronUp className="h-4 w-4" /> : <ChevronDown className="h-4 w-4" />}
        </span>
      </button>
      {open ? <CardContent className="space-y-6 border-t border-white/8 p-5">{children}</CardContent> : null}
    </Card>
  )
}

function TagEditor({
  label,
  info,
  value,
  onChange,
  placeholder
}: {
  label: string
  info: string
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
      <FieldLabel label={label} info={info} />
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

function MultiSelectDropdown({
  label,
  info,
  options,
  selected,
  onChange,
  placeholder
}: {
  label: string
  info: string
  options: string[]
  selected: string[]
  onChange: (value: string[]) => void
  placeholder: string
}) {
  const [open, setOpen] = useState(false)

  function toggleValue(value: string) {
    onChange(selected.includes(value) ? selected.filter((item) => item !== value) : [...selected, value])
  }

  const summary = selected.length === 0 ? placeholder : selected.length <= 2 ? selected.join(', ') : `${selected.length} models selected`

  return (
    <div className="space-y-2">
      <FieldLabel label={label} info={info} />
      <div className="rounded-2xl border border-white/10 bg-panelAlt">
        <button type="button" onClick={() => setOpen((value) => !value)} className="flex h-11 w-full items-center justify-between gap-4 px-4 text-left text-sm text-white">
          <span className="truncate text-white/75">{summary}</span>
          {open ? <ChevronUp className="h-4 w-4 text-white/45" /> : <ChevronDown className="h-4 w-4 text-white/45" />}
        </button>
        {open ? (
          <div className="border-t border-white/8 p-3">
            <div className="grid max-h-56 gap-2 overflow-auto">
              {options.map((option) => {
                const active = selected.includes(option)
                return (
                  <label key={option} className={`flex items-center gap-3 rounded-xl px-3 py-2 text-sm transition ${active ? 'bg-white/[0.06] text-white' : 'text-white/60 hover:bg-white/[0.03]'}`}>
                    <input
                      type="checkbox"
                      checked={active}
                      onChange={() => toggleValue(option)}
                      className="rounded border-white/10 bg-panelAlt"
                    />
                    <span>{option}</span>
                  </label>
                )
              })}
            </div>
          </div>
        ) : null}
      </div>
    </div>
  )
}

function PackSelector({
  selected,
  selectedRulesByPack,
  onTogglePack,
  onToggleRule
}: {
  selected: string[]
  selectedRulesByPack: Record<string, string[]>
  onTogglePack: (id: string) => void
  onToggleRule: (packId: string, ruleId: string) => void
}) {
  const [expanded, setExpanded] = useState<string | null>(selected[0] || null)

  return (
    <div className="space-y-3">
      {PACK_LIBRARY.map((pack) => {
        const active = selected.includes(pack.id)
        const open = expanded === pack.id
        const selectedRules = selectedRulesByPack[pack.id] || []

        return (
          <div key={pack.id} className={`rounded-3xl border p-4 transition ${active ? 'border-info/30 bg-info/10' : 'border-white/8 bg-panelAlt/70'}`}>
            <div className="flex flex-wrap items-start justify-between gap-3">
              <div>
                <div className="flex flex-wrap items-center gap-2">
                  <p className="text-sm font-medium text-white">{pack.name}</p>
                  {pack.audience ? <span className="rounded-full border border-white/10 bg-white/[0.03] px-2.5 py-1 text-[11px] text-white/45">{pack.audience}</span> : null}
                  {active ? <span className="rounded-full border border-info/20 bg-info/10 px-2.5 py-1 text-[11px] text-info">{selectedRules.length}/{pack.rules.length} rules</span> : null}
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
                  onClick={() => onTogglePack(pack.id)}
                  className={`inline-flex h-10 items-center rounded-xl px-4 text-sm font-medium transition ${active ? 'border border-white/10 bg-white text-black hover:bg-white/90' : 'border border-white/10 bg-white/[0.04] text-white hover:bg-white/[0.08]'}`}
                >
                  {active ? 'Selected' : 'Select pack'}
                </button>
              </div>
            </div>
            {open ? (
              <div className="mt-4 grid gap-3 md:grid-cols-2">
                {pack.rules.map((rule) => (
                  <label key={rule.id} className={`block rounded-2xl border p-4 transition ${active && selectedRules.includes(rule.id) ? 'border-info/20 bg-background/75' : 'border-white/8 bg-background/55 text-white/55'}`}>
                    <div className="flex items-start gap-3">
                      <input
                        type="checkbox"
                        checked={active && selectedRules.includes(rule.id)}
                        disabled={!active}
                        onChange={() => onToggleRule(pack.id, rule.id)}
                        className="mt-0.5 rounded border-white/10 bg-panelAlt"
                      />
                      <div>
                        <p className="text-sm font-medium text-white">{rule.name}</p>
                        <p className="mt-2 text-sm leading-6 text-white/45">{rule.description}</p>
                      </div>
                    </div>
                  </label>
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

function buildInitialRuleSelection(selectedPackIds: string[]) {
  return Object.fromEntries(
    PACK_LIBRARY.filter((pack) => selectedPackIds.includes(pack.id)).map((pack) => [pack.id, pack.rules.map((rule) => rule.id)])
  )
}

export function SubmitPageClient() {
  const router = useRouter()
  const [form, setForm] = useState<ScanCreatePayload>(DEMO_TEMPLATE)
  const [submitting, setSubmitting] = useState(false)
  const [progress, setProgress] = useState(0)
  const [error, setError] = useState<string | null>(null)
  const [savedCustomRules, setSavedCustomRules] = useState<CustomRuleDraft[]>([])
  const [selectedRulesByPack, setSelectedRulesByPack] = useState<Record<string, string[]>>(() => buildInitialRuleSelection(DEMO_TEMPLATE.selected_packs))
  const [openSection, setOpenSection] = useState<'basics' | 'architecture' | 'capabilities' | 'packs' | 'data'>('basics')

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
    const pack = PACK_LIBRARY.find((item) => item.id === id)
    if (!pack) return

    if (form.selected_packs.includes(id)) {
      update('selected_packs', form.selected_packs.filter((item) => item !== id))
      setSelectedRulesByPack((current) => {
        const next = { ...current }
        delete next[id]
        return next
      })
      return
    }

    update('selected_packs', [...form.selected_packs, id])
    setSelectedRulesByPack((current) => ({
      ...current,
      [id]: pack.rules.map((rule) => rule.id)
    }))
  }

  function togglePackRule(packId: string, ruleId: string) {
    if (!form.selected_packs.includes(packId)) return

    setSelectedRulesByPack((current) => {
      const currentRules = current[packId] || []
      return {
        ...current,
        [packId]: currentRules.includes(ruleId)
          ? currentRules.filter((item) => item !== ruleId)
          : [...currentRules, ruleId]
      }
    })
  }

  function toggleAdditionalCheck(id: string) {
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
      const packSelectionOverrides = form.selected_packs
        .map((packId) => {
          const pack = PACK_LIBRARY.find((item) => item.id === packId)
          if (!pack) return null
          const selectedRules = selectedRulesByPack[packId] || []
          const allRuleIds = pack.rules.map((rule) => rule.id)
          if (selectedRules.length === allRuleIds.length) return null
          return `PACK_RULE_SELECTION|pack=${packId}|rules=${selectedRules.join(',')}`
        })
        .filter(Boolean) as string[]

      const payload: ScanCreatePayload = {
        ...form,
        model: form.models[0] || form.model,
        custom_rules: [...savedCustomRules.map(formatCustomRule), ...packSelectionOverrides]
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
            Build the manifest in sections, pick only the rules you need, and launch a fresh scan into the report flow.
          </p>
        </div>
        <Button variant="secondary" onClick={() => {
          setForm(DEMO_TEMPLATE)
          setSelectedRulesByPack(buildInitialRuleSelection(DEMO_TEMPLATE.selected_packs))
        }}>
          <Sparkles className="h-4 w-4" />
          Load demo manifest
        </Button>
      </div>

      <div className="grid gap-6 xl:grid-cols-[1.08fr_minmax(320px,0.92fr)]">
        <div className="space-y-4">
          <AccordionSection
            title="Basics"
            subtitle="Name the agent, describe what it does, and define who owns it."
            summary={`${form.name || 'Unnamed agent'} · ${form.version || 'No version'}`}
            open={openSection === 'basics'}
            onToggle={() => setOpenSection(openSection === 'basics' ? 'architecture' : 'basics')}
          >
            <div className="grid gap-4 md:grid-cols-2">
              <div className="space-y-2">
                <FieldLabel label="Agent name" info="Use the product or internal workflow name that reviewers will recognize." />
                <input
                  value={form.name}
                  onChange={(event) => update('name', event.target.value)}
                  className="h-11 w-full rounded-2xl border border-white/10 bg-panelAlt px-4 text-sm text-white outline-none"
                />
              </div>
              <div className="space-y-2">
                <FieldLabel label="Version" info="Track the exact version being reviewed so rescans and approvals stay aligned." />
                <input
                  value={form.version}
                  onChange={(event) => update('version', event.target.value)}
                  className="h-11 w-full rounded-2xl border border-white/10 bg-panelAlt px-4 text-sm text-white outline-none"
                />
              </div>
              <div className="space-y-2">
                <FieldLabel label="Author" info="Person or team responsible for this manifest and follow-up remediation." />
                <input
                  value={form.author}
                  onChange={(event) => update('author', event.target.value)}
                  className="h-11 w-full rounded-2xl border border-white/10 bg-panelAlt px-4 text-sm text-white outline-none"
                />
              </div>
              <div className="space-y-2">
                <FieldLabel label="Contact" info="Email or alias approvers should use if the scan needs clarification." />
                <input
                  value={form.contact}
                  onChange={(event) => update('contact', event.target.value)}
                  className="h-11 w-full rounded-2xl border border-white/10 bg-panelAlt px-4 text-sm text-white outline-none"
                />
              </div>
            </div>

            <div className="space-y-2">
              <FieldLabel label="Description" info="Explain what the agent does, what systems it touches, and what business outcome it supports." />
              <textarea
                rows={4}
                value={form.description}
                onChange={(event) => update('description', event.target.value)}
                className="w-full rounded-2xl border border-white/10 bg-panelAlt px-4 py-3 text-sm text-white outline-none"
              />
            </div>
          </AccordionSection>

          <AccordionSection
            title="Architecture"
            subtitle="Choose the framework and models behind the agent."
            summary={`${selectedFramework?.label || 'No framework'} · ${form.models.length} model${form.models.length === 1 ? '' : 's'}`}
            open={openSection === 'architecture'}
            onToggle={() => setOpenSection(openSection === 'architecture' ? 'capabilities' : 'architecture')}
          >
            <div className="grid gap-4 md:grid-cols-2">
              <div className="space-y-2">
                <FieldLabel label="Framework" info="Pick the orchestration framework used to build the agent." />
                <select
                  value={form.framework}
                  onChange={(event) => update('framework', event.target.value)}
                  className="h-11 w-full rounded-2xl border border-white/10 bg-panelAlt px-4 text-sm text-white outline-none"
                >
                  {FRAMEWORK_OPTIONS.map((framework) => (
                    <option key={framework.id} value={framework.id}>{framework.label}</option>
                  ))}
                </select>
                {selectedFramework ? <p className="text-sm text-white/40">{selectedFramework.description}</p> : null}
              </div>
              <MultiSelectDropdown
                label="Models"
                info="Choose one or more models used by the agent. The first selected model becomes the primary model."
                options={MODEL_OPTIONS}
                selected={form.models}
                onChange={(value) => {
                  update('models', value)
                  if (value[0]) update('model', value[0])
                }}
                placeholder="Select one or more models"
              />
            </div>
          </AccordionSection>

          <AccordionSection
            title="Capabilities"
            subtitle="Describe what the agent can do, what access it has, and which external services it calls."
            summary={`${form.tools.length} tools · ${form.permissions.length} permissions · ${form.external_apis.length} APIs`}
            open={openSection === 'capabilities'}
            onToggle={() => setOpenSection(openSection === 'capabilities' ? 'packs' : 'capabilities')}
          >
            <TagEditor
              label="Tools"
              info="List direct actions like web_search, shell_exec, file_read, send_email, or update_crm."
              value={form.tools}
              onChange={(value) => update('tools', value)}
              placeholder="Type a tool and press Enter"
            />

            <TagEditor
              label="Permissions"
              info="List granted capabilities such as database_write, admin_access, read_all_emails, or export_records."
              value={form.permissions}
              onChange={(value) => update('permissions', value)}
              placeholder="Type a permission and press Enter"
            />

            <TagEditor
              label="External APIs"
              info="List the third-party services or domains the agent calls, like api.openai.com or salesforce.com."
              value={form.external_apis}
              onChange={(value) => update('external_apis', value)}
              placeholder="Type an external API and press Enter"
            />
          </AccordionSection>

          <AccordionSection
            title="Packs & rules"
            subtitle="Select the right packs, turn on additional checks, and tailor the exact rules included in the scan."
            summary={`${form.selected_packs.length} packs · ${form.selected_extra_rules.length} additional checks · ${savedCustomRules.length} custom rules`}
            open={openSection === 'packs'}
            onToggle={() => setOpenSection(openSection === 'packs' ? 'data' : 'packs')}
          >
            <div className="space-y-3">
              <FieldLabel label="Rule packs" info="Pick one or more packs, then expand them to uncheck rules you do not want included." />
              <PackSelector
                selected={form.selected_packs}
                selectedRulesByPack={selectedRulesByPack}
                onTogglePack={togglePack}
                onToggleRule={togglePackRule}
              />
            </div>

            <div className="space-y-3">
              <FieldLabel label="Additional checks" info="Optional overlays for stricter review. These replace the vague “Extra rules” label." />
              <AdditionalChecksSelector selected={form.selected_extra_rules} onToggle={toggleAdditionalCheck} />
            </div>

            <div className="space-y-3">
              <div className="flex flex-wrap items-center justify-between gap-3">
                <FieldLabel label="Custom rules" info="Company-specific rules created in Frameworks. These will be attached to the scan payload automatically." />
                <Link href="/frameworks" className="inline-flex h-10 items-center gap-2 rounded-xl border border-white/10 px-4 text-sm text-white/70 transition hover:bg-white/[0.03] hover:text-white">
                  Manage custom rules
                  <ArrowRight className="h-4 w-4" />
                </Link>
              </div>
              <div className="rounded-3xl border border-white/8 bg-panelAlt/70 p-4">
                {!savedCustomRules.length ? (
                  <p className="text-sm text-white/45">No custom rules saved yet.</p>
                ) : (
                  <div className="space-y-3">
                    {savedCustomRules.map((rule) => (
                      <div key={rule.id} className="rounded-2xl border border-white/8 bg-background/70 px-4 py-3">
                        <div className="flex flex-wrap items-center gap-2">
                          <p className="text-sm font-medium text-white">{rule.title}</p>
                          <span className="rounded-full border border-white/10 bg-white/[0.03] px-2.5 py-1 text-[11px] text-white/45">{rule.severity}</span>
                        </div>
                        <p className="mt-2 text-sm leading-6 text-white/45">{rule.detection}</p>
                      </div>
                    ))}
                  </div>
                )}
              </div>
            </div>
          </AccordionSection>

          <AccordionSection
            title="Data access & run"
            subtitle="Declare sensitive data usage, explain write access, and launch the scan."
            summary={`${form.data_access.read ? 'Reads data' : 'No read'} · ${form.data_access.write ? 'Writes data' : 'No write'}`}
            open={openSection === 'data'}
            onToggle={() => setOpenSection(openSection === 'data' ? 'basics' : 'data')}
          >
            <div className="rounded-3xl border border-white/8 bg-panelAlt/70 p-5">
              <div className="flex items-center gap-3">
                <Shield className="h-5 w-5 text-info" />
                <div>
                  <p className="text-sm font-medium text-white">Data access</p>
                  <p className="mt-1 text-sm text-white/40">Declare whether the agent reads or writes sensitive data and why the write path exists.</p>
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
                <FieldLabel label="Reason for write access" info="Explain why the write action exists and what business workflow depends on it." />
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
          </AccordionSection>
        </div>

        <div className="space-y-6">
          <Card>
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
            <CardContent className="space-y-3 p-5 text-sm text-white/50">
              {[
                'A new scan appears on the dashboard.',
                'The report shows score, issues, sandbox results, and remediation.',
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

echo "Batch 4.2 files written."
