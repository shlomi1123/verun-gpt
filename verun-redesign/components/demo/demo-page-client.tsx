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
