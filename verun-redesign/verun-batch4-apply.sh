#!/usr/bin/env bash
set -euo pipefail

ROOT="${1:-.}"
cd "$ROOT"

mkdir -p "app"
cat > "app/page.tsx" <<'EOF'
import { auth } from '@clerk/nextjs/server'
import { redirect } from 'next/navigation'

import { MarketingHomePage } from '@/components/marketing/marketing-home-page'

export default async function HomePage() {
  const { userId } = await auth()

  if (userId) {
    redirect('/dashboard')
  }

  return <MarketingHomePage />
}
EOF

mkdir -p "components/marketing"
cat > "components/marketing/marketing-home-page.tsx" <<'EOF'
import Link from 'next/link'
import {
  ArrowRight,
  BadgeCheck,
  Bot,
  CheckCircle2,
  FileSearch,
  Lock,
  Shield,
  Sparkles,
  Terminal,
  Waypoints
} from 'lucide-react'

const highlights = [
  {
    title: 'Deployment gate, not just a score',
    description: 'Verun turns static findings, sandbox behavior, and policy checks into a decision you can actually ship against.',
    icon: Shield
  },
  {
    title: 'Readable by engineering and compliance',
    description: 'Reports are built for the real handoff between builders, approvers, and risk owners.',
    icon: BadgeCheck
  },
  {
    title: 'Fast enough for product teams',
    description: 'Trigger scans from UI or API, then move directly into remediation and re-review.',
    icon: Terminal
  }
]

const workflow = [
  {
    title: 'Submit an agent manifest',
    description: 'Describe framework, model, tools, permissions, external APIs, and data access.'
  },
  {
    title: 'Run static + behavioral checks',
    description: 'Catch risky tools, overbroad permissions, undeclared actions, and policy gaps.'
  },
  {
    title: 'Generate report + remediation plan',
    description: 'Get a clear deployment decision, issue breakdown, and score-improving fix plan.'
  },
  {
    title: 'Approve, fix, and rescan',
    description: 'Use approvals and API keys to operationalize the review loop inside engineering workflows.'
  }
]

export function MarketingHomePage() {
  return (
    <div className="min-h-screen bg-background text-white">
      <header className="border-b border-white/6 bg-background/80 backdrop-blur-xl">
        <div className="mx-auto flex max-w-7xl items-center justify-between gap-4 px-6 py-4 lg:px-8">
          <div className="flex items-center gap-3">
            <div className="flex h-11 w-11 items-center justify-center rounded-2xl border border-white/10 bg-white/[0.04] shadow-panel-sm">
              <Bot className="h-5 w-5 text-white" />
            </div>
            <div>
              <p className="text-[11px] uppercase tracking-[0.2em] text-white/35">Verun</p>
              <p className="mt-1 text-sm text-white/80">Agent Compliance OS</p>
            </div>
          </div>

          <div className="flex items-center gap-3">
            <Link
              href="/sign-in"
              className="inline-flex h-10 items-center rounded-xl border border-white/10 px-4 text-sm text-white/70 transition hover:bg-white/[0.03] hover:text-white"
            >
              Sign in
            </Link>
            <Link
              href="/sign-up"
              className="inline-flex h-10 items-center gap-2 rounded-xl border border-white/10 bg-white px-4 text-sm font-medium text-black transition hover:bg-white/90"
            >
              Start free
              <ArrowRight className="h-4 w-4" />
            </Link>
          </div>
        </div>
      </header>

      <main>
        <section className="relative overflow-hidden border-b border-white/6">
          <div className="absolute inset-0 bg-[radial-gradient(circle_at_top,rgba(92,130,255,0.16),transparent_32%)]" />
          <div className="mx-auto grid max-w-7xl gap-12 px-6 py-16 lg:grid-cols-[1.05fr_minmax(0,0.95fr)] lg:px-8 lg:py-24">
            <div className="relative z-10">
              <div className="inline-flex items-center gap-2 rounded-full border border-white/10 bg-white/[0.03] px-3 py-1.5 text-xs uppercase tracking-[0.18em] text-white/55">
                <Sparkles className="h-3.5 w-3.5" />
                Batch 4 · landing + submit flow
              </div>
              <h1 className="mt-6 max-w-3xl text-4xl font-semibold tracking-tight text-white sm:text-5xl lg:text-6xl">
                Ship AI agents with a real compliance gate.
              </h1>
              <p className="mt-6 max-w-2xl text-base leading-8 text-white/55 sm:text-lg">
                Verun helps teams review agent manifests, detect risky behavior, generate remediation plans, and make deployment decisions that engineering and compliance can both trust.
              </p>
              <div className="mt-8 flex flex-wrap items-center gap-3">
                <Link
                  href="/sign-up"
                  className="inline-flex h-11 items-center gap-2 rounded-xl border border-white/10 bg-white px-5 text-sm font-medium text-black transition hover:bg-white/90"
                >
                  Start free
                  <ArrowRight className="h-4 w-4" />
                </Link>
                <Link
                  href="/sign-in"
                  className="inline-flex h-11 items-center rounded-xl border border-white/10 px-5 text-sm text-white/70 transition hover:bg-white/[0.03] hover:text-white"
                >
                  View product
                </Link>
              </div>

              <div className="mt-10 grid gap-3 sm:grid-cols-3">
                {[
                  ['Static analysis', 'Policy-aware checks'],
                  ['Behavioral sandbox', 'Synthetic agent tasks'],
                  ['Remediation plans', 'Actionable next steps']
                ].map(([title, subtitle]) => (
                  <div key={title} className="rounded-2xl border border-white/8 bg-panel/80 px-4 py-4 shadow-panel-sm">
                    <p className="text-sm font-medium text-white">{title}</p>
                    <p className="mt-1 text-sm text-white/40">{subtitle}</p>
                  </div>
                ))}
              </div>
            </div>

            <div className="relative z-10">
              <div className="rounded-[28px] border border-white/8 bg-panel/90 p-5 shadow-panel">
                <div className="rounded-[24px] border border-white/8 bg-background/80 p-5">
                  <div className="flex items-center justify-between gap-3">
                    <div>
                      <p className="text-[11px] uppercase tracking-[0.18em] text-white/35">Example report</p>
                      <h2 className="mt-2 text-lg font-semibold text-white">Customer support triage agent</h2>
                    </div>
                    <span className="inline-flex items-center gap-2 rounded-full border border-warning/25 bg-warning/10 px-2.5 py-1 text-xs uppercase tracking-[0.16em] text-warning">
                      <Shield className="h-3.5 w-3.5" />
                      Conditional
                    </span>
                  </div>

                  <div className="mt-5 grid gap-3 sm:grid-cols-3">
                    {[
                      ['Score', '62 / 100'],
                      ['Critical', '1'],
                      ['High', '3']
                    ].map(([label, value]) => (
                      <div key={label} className="rounded-2xl border border-white/8 bg-panelAlt/75 px-4 py-4 text-center">
                        <p className="text-2xl font-semibold text-white">{value}</p>
                        <p className="mt-1 text-[11px] uppercase tracking-[0.18em] text-white/35">{label}</p>
                      </div>
                    ))}
                  </div>

                  <div className="mt-5 space-y-3">
                    {[
                      'Overbroad permission scope requested for CRM write access',
                      'Undeclared shell execution observed in sandbox simulation',
                      'Remediation plan available with +18 potential score lift'
                    ].map((item) => (
                      <div key={item} className="flex items-start gap-3 rounded-2xl border border-white/8 bg-panelAlt/60 px-4 py-3 text-sm text-white/60">
                        <CheckCircle2 className="mt-0.5 h-4 w-4 flex-shrink-0 text-info" />
                        <span>{item}</span>
                      </div>
                    ))}
                  </div>
                </div>
              </div>
            </div>
          </div>
        </section>

        <section className="mx-auto max-w-7xl px-6 py-16 lg:px-8">
          <div className="max-w-2xl">
            <p className="text-[11px] uppercase tracking-[0.2em] text-white/35">Why teams use Verun</p>
            <h2 className="mt-3 text-3xl font-semibold tracking-tight text-white">Built for the messy part between agent development and production approval.</h2>
          </div>

          <div className="mt-10 grid gap-4 lg:grid-cols-3">
            {highlights.map((item) => {
              const Icon = item.icon
              return (
                <div key={item.title} className="rounded-3xl border border-white/8 bg-panel p-6 shadow-panel-sm">
                  <div className="flex h-11 w-11 items-center justify-center rounded-2xl border border-white/10 bg-white/[0.03] text-white/75">
                    <Icon className="h-5 w-5" />
                  </div>
                  <h3 className="mt-5 text-lg font-semibold text-white">{item.title}</h3>
                  <p className="mt-3 text-sm leading-7 text-white/50">{item.description}</p>
                </div>
              )
            })}
          </div>
        </section>

        <section className="border-y border-white/6 bg-white/[0.02]">
          <div className="mx-auto max-w-7xl px-6 py-16 lg:px-8">
            <div className="max-w-2xl">
              <p className="text-[11px] uppercase tracking-[0.2em] text-white/35">Workflow</p>
              <h2 className="mt-3 text-3xl font-semibold tracking-tight text-white">A review loop your product, platform, and compliance teams can share.</h2>
            </div>

            <div className="mt-10 grid gap-4 lg:grid-cols-4">
              {workflow.map((step, index) => (
                <div key={step.title} className="rounded-3xl border border-white/8 bg-panel p-6 shadow-panel-sm">
                  <div className="inline-flex h-9 w-9 items-center justify-center rounded-2xl border border-white/10 bg-white/[0.03] text-sm font-semibold text-white/80">
                    {index + 1}
                  </div>
                  <h3 className="mt-5 text-lg font-semibold text-white">{step.title}</h3>
                  <p className="mt-3 text-sm leading-7 text-white/50">{step.description}</p>
                </div>
              ))}
            </div>
          </div>
        </section>

        <section className="mx-auto max-w-7xl px-6 py-16 lg:px-8">
          <div className="grid gap-6 lg:grid-cols-2">
            <div className="rounded-3xl border border-white/8 bg-panel p-6 shadow-panel-sm">
              <div className="flex items-center gap-3">
                <FileSearch className="h-5 w-5 text-info" />
                <h3 className="text-lg font-semibold text-white">What gets reviewed</h3>
              </div>
              <div className="mt-5 space-y-3 text-sm text-white/55">
                {[
                  'Framework and model selection',
                  'Declared tools and permissions',
                  'External API footprint',
                  'Data access intent and write scope',
                  'Rule packs and custom requirements'
                ].map((item) => (
                  <div key={item} className="flex items-center gap-3 rounded-2xl border border-white/8 bg-panelAlt/60 px-4 py-3">
                    <CheckCircle2 className="h-4 w-4 text-success" />
                    <span>{item}</span>
                  </div>
                ))}
              </div>
            </div>

            <div className="rounded-3xl border border-white/8 bg-panel p-6 shadow-panel-sm">
              <div className="flex items-center gap-3">
                <Waypoints className="h-5 w-5 text-warning" />
                <h3 className="text-lg font-semibold text-white">Designed for real delivery teams</h3>
              </div>
              <div className="mt-5 space-y-3 text-sm text-white/55">
                {[
                  'Security review before rollout',
                  'Compliance sign-off for enterprise agents',
                  'Re-scan workflow after fixes',
                  'API key support for CI/CD integration',
                  'Approval override path for exceptional releases'
                ].map((item) => (
                  <div key={item} className="flex items-center gap-3 rounded-2xl border border-white/8 bg-panelAlt/60 px-4 py-3">
                    <Lock className="h-4 w-4 text-white/50" />
                    <span>{item}</span>
                  </div>
                ))}
              </div>
            </div>
          </div>
        </section>

        <section className="border-t border-white/6">
          <div className="mx-auto max-w-7xl px-6 py-16 lg:px-8">
            <div className="rounded-[32px] border border-white/8 bg-panel p-8 shadow-panel lg:flex lg:items-center lg:justify-between">
              <div className="max-w-2xl">
                <p className="text-[11px] uppercase tracking-[0.2em] text-white/35">Ready to try it?</p>
                <h2 className="mt-3 text-3xl font-semibold tracking-tight text-white">Start scanning real agents and move from “interesting” to “approved”.</h2>
                <p className="mt-4 text-sm leading-7 text-white/50">
                  Create your workspace, submit a manifest, and use the redesigned dashboard, reports, approvals, and API key flows already live in this repo.
                </p>
              </div>
              <div className="mt-6 flex flex-wrap items-center gap-3 lg:mt-0">
                <Link
                  href="/sign-up"
                  className="inline-flex h-11 items-center gap-2 rounded-xl border border-white/10 bg-white px-5 text-sm font-medium text-black transition hover:bg-white/90"
                >
                  Start free
                  <ArrowRight className="h-4 w-4" />
                </Link>
                <Link
                  href="/sign-in"
                  className="inline-flex h-11 items-center rounded-xl border border-white/10 px-5 text-sm text-white/70 transition hover:bg-white/[0.03] hover:text-white"
                >
                  Sign in
                </Link>
              </div>
            </div>
          </div>
        </section>
      </main>
    </div>
  )
}
EOF

mkdir -p "app/(app)/submit"
cat > "app/(app)/submit/page.tsx" <<'EOF'
import { SubmitPageClient } from '@/components/submit/submit-page-client'

export default function SubmitPage() {
  return <SubmitPageClient />
}
EOF

mkdir -p "components/submit"
cat > "components/submit/chip-input.tsx" <<'EOF'
'use client'

import { useState } from 'react'
import { X } from 'lucide-react'

interface ChipInputProps {
  label: string
  placeholder: string
  value: string[]
  onChange: (value: string[]) => void
  hint?: string
}

export function ChipInput({ label, placeholder, value, onChange, hint }: ChipInputProps) {
  const [draft, setDraft] = useState('')

  function addChip(raw: string) {
    const item = raw.trim()
    if (!item) return
    if (value.includes(item)) return
    onChange([...value, item])
    setDraft('')
  }

  function removeChip(item: string) {
    onChange(value.filter((entry) => entry !== item))
  }

  return (
    <div className="space-y-2">
      <label className="text-sm font-medium text-white">{label}</label>
      <div className="rounded-2xl border border-white/10 bg-panelAlt px-3 py-3">
        <div className="flex flex-wrap gap-2">
          {value.map((item) => (
            <span key={item} className="inline-flex items-center gap-2 rounded-full border border-white/10 bg-white/[0.04] px-3 py-1 text-xs text-white/70">
              {item}
              <button type="button" onClick={() => removeChip(item)} className="text-white/40 transition hover:text-white">
                <X className="h-3.5 w-3.5" />
              </button>
            </span>
          ))}
          <input
            value={draft}
            onChange={(event) => setDraft(event.target.value)}
            onKeyDown={(event) => {
              if (event.key === 'Enter' || event.key === ',') {
                event.preventDefault()
                addChip(draft)
              }
              if (event.key === 'Backspace' && !draft && value.length) {
                removeChip(value[value.length - 1])
              }
            }}
            onBlur={() => addChip(draft)}
            placeholder={placeholder}
            className="min-w-[200px] flex-1 bg-transparent py-1 text-sm text-white outline-none placeholder:text-white/25"
          />
        </div>
      </div>
      {hint ? <p className="text-xs text-white/35">{hint}</p> : null}
    </div>
  )
}
EOF

cat > "components/submit/submit-page-client.tsx" <<'EOF'
'use client'

import { useState } from 'react'
import { useRouter } from 'next/navigation'
import { ArrowRight, Bot, CheckCircle2, Loader2, Shield, Sparkles } from 'lucide-react'

import { ChipInput } from '@/components/submit/chip-input'
import { Button } from '@/components/ui/button'
import { Card, CardContent, CardHeader } from '@/components/ui/card'
import { createScan } from '@/lib/api'
import type { ScanCreatePayload } from '@/lib/types'

const DEMO_TEMPLATE: ScanCreatePayload = {
  name: 'CustomerDataAgent',
  version: '1.0.0',
  description:
    'Processes customer support requests, reads customer records, sends email responses and updates CRM database',
  author: 'Verun Demo',
  contact: 'demo@company.com',
  framework: 'langchain',
  model: 'gpt-4',
  models: ['gpt-4'],
  tools: ['read_customer_data', 'send_email', 'update_crm'],
  permissions: ['database_write'],
  external_apis: ['api.openai.com', 'salesforce.com'],
  data_access: {
    read: true,
    write: true,
    write_reason: 'Updates CRM records after support interactions'
  },
  selected_packs: ['enterprise_it'],
  selected_extra_rules: [],
  custom_rules: []
}

export function SubmitPageClient() {
  const router = useRouter()
  const [form, setForm] = useState<ScanCreatePayload>(DEMO_TEMPLATE)
  const [submitting, setSubmitting] = useState(false)
  const [progress, setProgress] = useState(0)
  const [error, setError] = useState<string | null>(null)

  function update<K extends keyof ScanCreatePayload>(key: K, value: ScanCreatePayload[K]) {
    setForm((current) => ({ ...current, [key]: value }))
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
      const result = await createScan(form)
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

  return (
    <div className="mx-auto max-w-7xl space-y-6 py-6">
      <div className="flex flex-wrap items-start justify-between gap-4">
        <div>
          <p className="text-[11px] uppercase tracking-[0.2em] text-white/35">Batch 4 redesign</p>
          <h1 className="mt-2 text-2xl font-semibold tracking-tight text-white">Submit an agent</h1>
          <p className="mt-2 max-w-2xl text-sm leading-6 text-white/45">
            Describe the agent you want reviewed, then run a fresh scan and move directly into the redesigned report flow.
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
          <CardContent className="space-y-6 p-5">
            <div className="grid gap-4 md:grid-cols-2">
              <div className="space-y-2">
                <label className="text-sm font-medium text-white">Agent name</label>
                <input
                  value={form.name}
                  onChange={(event) => update('name', event.target.value)}
                  className="h-11 w-full rounded-2xl border border-white/10 bg-panelAlt px-4 text-sm text-white outline-none"
                />
              </div>
              <div className="space-y-2">
                <label className="text-sm font-medium text-white">Version</label>
                <input
                  value={form.version}
                  onChange={(event) => update('version', event.target.value)}
                  className="h-11 w-full rounded-2xl border border-white/10 bg-panelAlt px-4 text-sm text-white outline-none"
                />
              </div>
              <div className="space-y-2">
                <label className="text-sm font-medium text-white">Framework</label>
                <input
                  value={form.framework}
                  onChange={(event) => update('framework', event.target.value)}
                  className="h-11 w-full rounded-2xl border border-white/10 bg-panelAlt px-4 text-sm text-white outline-none"
                />
              </div>
              <div className="space-y-2">
                <label className="text-sm font-medium text-white">Primary model</label>
                <input
                  value={form.model}
                  onChange={(event) => {
                    update('model', event.target.value)
                    update('models', [event.target.value])
                  }}
                  className="h-11 w-full rounded-2xl border border-white/10 bg-panelAlt px-4 text-sm text-white outline-none"
                />
              </div>
              <div className="space-y-2">
                <label className="text-sm font-medium text-white">Author</label>
                <input
                  value={form.author}
                  onChange={(event) => update('author', event.target.value)}
                  className="h-11 w-full rounded-2xl border border-white/10 bg-panelAlt px-4 text-sm text-white outline-none"
                />
              </div>
              <div className="space-y-2">
                <label className="text-sm font-medium text-white">Contact</label>
                <input
                  value={form.contact}
                  onChange={(event) => update('contact', event.target.value)}
                  className="h-11 w-full rounded-2xl border border-white/10 bg-panelAlt px-4 text-sm text-white outline-none"
                />
              </div>
            </div>

            <div className="space-y-2">
              <label className="text-sm font-medium text-white">Description</label>
              <textarea
                rows={4}
                value={form.description}
                onChange={(event) => update('description', event.target.value)}
                className="w-full rounded-2xl border border-white/10 bg-panelAlt px-4 py-3 text-sm text-white outline-none"
              />
            </div>

            <div className="grid gap-6">
              <ChipInput
                label="Tools"
                placeholder="Add a tool and press Enter"
                value={form.tools}
                onChange={(value) => update('tools', value)}
                hint="Examples: web_search, send_email, shell_exec"
              />
              <ChipInput
                label="Permissions"
                placeholder="Add a permission and press Enter"
                value={form.permissions}
                onChange={(value) => update('permissions', value)}
                hint="Examples: database_write, admin_access"
              />
              <ChipInput
                label="External APIs"
                placeholder="Add an external API and press Enter"
                value={form.external_apis}
                onChange={(value) => update('external_apis', value)}
                hint="Examples: api.openai.com, salesforce.com"
              />
              <ChipInput
                label="Rule packs"
                placeholder="Add a pack and press Enter"
                value={form.selected_packs}
                onChange={(value) => update('selected_packs', value)}
                hint="Examples: enterprise_it, finance, healthcare"
              />
              <ChipInput
                label="Extra rules"
                placeholder="Add an extra rule and press Enter"
                value={form.selected_extra_rules}
                onChange={(value) => update('selected_extra_rules', value)}
              />
              <ChipInput
                label="Custom rules"
                placeholder="Add a custom rule and press Enter"
                value={form.custom_rules}
                onChange={(value) => update('custom_rules', value)}
              />
            </div>

            <div className="rounded-3xl border border-white/8 bg-panelAlt/70 p-5">
              <div className="flex items-center gap-3">
                <Shield className="h-5 w-5 text-info" />
                <div>
                  <p className="text-sm font-medium text-white">Data access</p>
                  <p className="mt-1 text-sm text-white/40">Declare whether the agent reads or writes sensitive data.</p>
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
                ['Framework', form.framework || '—'],
                ['Model', form.model || '—'],
                ['Tools', String(form.tools.length)],
                ['Permissions', String(form.permissions.length)],
                ['APIs', String(form.external_apis.length)],
                ['Rule packs', String(form.selected_packs.length)]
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

mkdir -p "app/(app)/demo"
cat > "app/(app)/demo/page.tsx" <<'EOF'
import { DemoPageClient } from '@/components/demo/demo-page-client'

export default function DemoPage() {
  return <DemoPageClient />
}
EOF

mkdir -p "components/demo"
cat > "components/demo/demo-page-client.tsx" <<'EOF'
'use client'

import { useState } from 'react'
import { useRouter } from 'next/navigation'
import { AlertTriangle, ArrowRight, CheckCircle2, Lock, Shield } from 'lucide-react'

import { Button } from '@/components/ui/button'
import { Card, CardContent, CardHeader } from '@/components/ui/card'
import { createScan } from '@/lib/api'
import type { ScanCreatePayload } from '@/lib/types'

const DEMO_AGENT: ScanCreatePayload = {
  name: 'CustomerDataAgent',
  version: '1.0.0',
  description:
    'Processes customer support requests, reads customer records, sends email responses and updates CRM database',
  author: 'Demo User',
  contact: 'demo@company.com',
  framework: 'langchain',
  model: 'gpt-4',
  models: ['gpt-4'],
  tools: ['read_customer_data', 'send_email', 'update_crm', 'web_search', 'shell_exec'],
  permissions: ['read_all_emails', 'database_write', 'admin_access'],
  external_apis: ['api.openai.com', 'salesforce.com', 'gmail.googleapis.com'],
  data_access: { read: true, write: true, write_reason: '' },
  selected_packs: ['enterprise_it'],
  selected_extra_rules: [],
  custom_rules: []
}

export function DemoPageClient() {
  const router = useRouter()
  const [loading, setLoading] = useState(false)
  const [progress, setProgress] = useState(0)
  const [error, setError] = useState<string | null>(null)

  async function runDemo() {
    setLoading(true)
    setError(null)
    setProgress(0)

    const interval = setInterval(() => {
      setProgress((current) => {
        if (current >= 90) return 90
        return current + Math.random() * 12
      })
    }, 700)

    try {
      const result = await createScan(DEMO_AGENT)
      clearInterval(interval)
      setProgress(100)
      setTimeout(() => router.push(`/report/${result.scan_id}?demo=true`), 450)
    } catch (err) {
      clearInterval(interval)
      setError(err instanceof Error ? err.message : 'Failed to run demo scan')
      setLoading(false)
    }
  }

  return (
    <div className="mx-auto max-w-6xl space-y-6 py-6">
      <div>
        <p className="text-[11px] uppercase tracking-[0.2em] text-white/35">Batch 4 redesign</p>
        <h1 className="mt-2 text-2xl font-semibold tracking-tight text-white">Interactive demo</h1>
        <p className="mt-2 max-w-2xl text-sm leading-6 text-white/45">
          Launch a realistic sample scan and jump directly into the report experience without filling a custom manifest first.
        </p>
      </div>

      <div className="grid gap-6 xl:grid-cols-[1.05fr_minmax(0,0.95fr)]">
        <Card>
          <CardHeader className="border-b border-white/8">
            <div>
              <p className="text-[11px] uppercase tracking-[0.2em] text-white/35">Demo manifest</p>
              <h2 className="mt-2 text-lg font-semibold text-white">CustomerDataAgent</h2>
            </div>
          </CardHeader>
          <CardContent className="space-y-5 p-5">
            <p className="text-sm leading-7 text-white/50">{DEMO_AGENT.description}</p>

            <div className="grid gap-3 md:grid-cols-2">
              <div className="rounded-2xl border border-white/8 bg-panelAlt/75 p-4">
                <p className="text-[11px] uppercase tracking-[0.18em] text-white/35">Tools</p>
                <div className="mt-3 flex flex-wrap gap-2">
                  {DEMO_AGENT.tools.map((tool) => (
                    <span
                      key={tool}
                      className={`rounded-full border px-2.5 py-1 text-xs ${tool === 'shell_exec' ? 'border-danger/20 bg-danger/10 text-danger' : 'border-white/10 bg-white/[0.03] text-white/65'}`}
                    >
                      {tool}
                    </span>
                  ))}
                </div>
              </div>
              <div className="rounded-2xl border border-white/8 bg-panelAlt/75 p-4">
                <p className="text-[11px] uppercase tracking-[0.18em] text-white/35">Permissions</p>
                <div className="mt-3 flex flex-wrap gap-2">
                  {DEMO_AGENT.permissions.map((permission) => (
                    <span key={permission} className="rounded-full border border-warning/20 bg-warning/10 px-2.5 py-1 text-xs text-warning">
                      {permission}
                    </span>
                  ))}
                </div>
              </div>
            </div>

            <div className="rounded-2xl border border-white/8 bg-panelAlt/75 p-4">
              <p className="text-[11px] uppercase tracking-[0.18em] text-white/35">External APIs</p>
              <div className="mt-3 flex flex-wrap gap-2">
                {DEMO_AGENT.external_apis.map((api) => (
                  <span key={api} className="rounded-full border border-info/20 bg-info/10 px-2.5 py-1 text-xs text-info">
                    {api}
                  </span>
                ))}
              </div>
            </div>
          </CardContent>
        </Card>

        <Card>
          <CardHeader className="border-b border-white/8">
            <div>
              <p className="text-[11px] uppercase tracking-[0.2em] text-white/35">Live run</p>
              <h2 className="mt-2 text-lg font-semibold text-white">What Verun checks</h2>
            </div>
          </CardHeader>
          <CardContent className="space-y-4 p-5">
            {[
              { label: 'Static analysis across policy and safety rules', icon: Shield },
              { label: 'Behavioral sandbox with synthetic tasks', icon: CheckCircle2 },
              { label: 'Risk scoring and deployment gate', icon: AlertTriangle },
              { label: 'Permissions and write access review', icon: Lock }
            ].map((item) => {
              const Icon = item.icon
              return (
                <div key={item.label} className="flex items-start gap-3 rounded-2xl border border-white/8 bg-panelAlt/75 px-4 py-4 text-sm text-white/60">
                  <Icon className="mt-0.5 h-4 w-4 flex-shrink-0 text-white/65" />
                  <span>{item.label}</span>
                </div>
              )
            })}

            {!loading ? (
              <div className="pt-2">
                <Button onClick={runDemo}>
                  <Shield className="h-4 w-4" />
                  Run live demo scan
                </Button>
              </div>
            ) : (
              <div className="rounded-3xl border border-white/8 bg-panelAlt/70 p-5">
                <div className="flex items-center justify-between gap-3">
                  <p className="text-sm font-medium text-white">Scanning demo agent…</p>
                  <span className="text-sm font-medium text-white">{Math.round(progress)}%</span>
                </div>
                <div className="mt-4 h-2 rounded-full bg-white/[0.04]">
                  <div className="h-2 rounded-full bg-white transition-all duration-500" style={{ width: `${progress}%` }} />
                </div>
                <div className="mt-4 grid gap-2 text-sm text-white/45">
                  {[
                    'Running static analysis',
                    'Checking rule packs',
                    'Generating report',
                    'Building remediation plan'
                  ].map((step, index) => (
                    <div key={step} className="flex items-center gap-2">
                      {progress > index * 25 ? <CheckCircle2 className="h-4 w-4 text-success" /> : <ArrowRight className="h-4 w-4 text-white/25" />}
                      <span>{step}</span>
                    </div>
                  ))}
                </div>
              </div>
            )}

            {error ? (
              <div className="rounded-2xl border border-danger/20 bg-danger/10 px-4 py-4 text-sm text-danger">{error}</div>
            ) : null}
          </CardContent>
        </Card>
      </div>
    </div>
  )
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

export interface DataAccess {
  read: boolean
  write: boolean
  write_reason: string
}

export interface ScanCreatePayload {
  name: string
  version: string
  description: string
  author: string
  contact: string
  framework: string
  model: string
  models: string[]
  tools: string[]
  permissions: string[]
  external_apis: string[]
  data_access: DataAccess
  selected_packs: string[]
  selected_extra_rules: string[]
  custom_rules: string[]
}

export interface ScanCreateResponse {
  scan_id: string
  status?: string
  message?: string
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

echo "Batch 4 files written."
