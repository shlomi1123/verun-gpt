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
