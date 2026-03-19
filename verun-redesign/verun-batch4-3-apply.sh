#!/usr/bin/env bash
set -euo pipefail

ROOT="${1:-.}"
cd "$ROOT"

mkdir -p "components/frameworks"
cat > "components/frameworks/frameworks-page-client.tsx" <<'EOF'
'use client'

import { useEffect, useMemo, useState } from 'react'
import Link from 'next/link'
import { ArrowRight, CheckCircle2, ChevronDown, ChevronUp, Plus, Save, Trash2 } from 'lucide-react'

import { Card, CardContent } from '@/components/ui/card'
import { Button } from '@/components/ui/button'
import { InfoHint } from '@/components/ui/info-hint'
import { ADDITIONAL_CHECKS, type CustomRuleDraft, FRAMEWORK_OPTIONS, formatCustomRule, PACK_LIBRARY } from '@/lib/catalog'

const CUSTOM_RULES_STORAGE_KEY = 'verun.customRules'
const PREFERRED_FRAMEWORK_STORAGE_KEY = 'verun.preferredFramework'
const PREFERRED_PACKS_STORAGE_KEY = 'verun.preferredPacks'

const emptyRule = {
  title: '',
  severity: 'medium',
  category: '',
  detection: '',
  fix: ''
} satisfies Omit<CustomRuleDraft, 'id'>

function Section({
  title,
  subtitle,
  open,
  onToggle,
  summary,
  children
}: {
  title: string
  subtitle: string
  open: boolean
  onToggle: () => void
  summary?: string
  children: React.ReactNode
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

export function FrameworksPageClient() {
  const [customRules, setCustomRules] = useState<CustomRuleDraft[]>([])
  const [draft, setDraft] = useState<Omit<CustomRuleDraft, 'id'>>(emptyRule)
  const [selectedFramework, setSelectedFramework] = useState('langchain')
  const [selectedPacks, setSelectedPacks] = useState<string[]>(['enterprise_it'])
  const [expandedPackId, setExpandedPackId] = useState<string | null>(null)
  const [savedMessage, setSavedMessage] = useState('')
  const [openSection, setOpenSection] = useState<'frameworks' | 'packs' | 'custom'>('frameworks')

  useEffect(() => {
    const rawRules = window.localStorage.getItem(CUSTOM_RULES_STORAGE_KEY)
    const rawFramework = window.localStorage.getItem(PREFERRED_FRAMEWORK_STORAGE_KEY)
    const rawPacks = window.localStorage.getItem(PREFERRED_PACKS_STORAGE_KEY)

    if (rawRules) {
      try {
        setCustomRules(JSON.parse(rawRules) as CustomRuleDraft[])
      } catch {
        // ignore bad local storage
      }
    }

    if (rawFramework) {
      setSelectedFramework(rawFramework)
    }

    if (rawPacks) {
      try {
        const parsed = JSON.parse(rawPacks) as string[]
        if (Array.isArray(parsed) && parsed.length) {
          setSelectedPacks(parsed)
        }
      } catch {
        // ignore bad local storage
      }
    }
  }, [])

  function persistCustomRules(next: CustomRuleDraft[]) {
    setCustomRules(next)
    window.localStorage.setItem(CUSTOM_RULES_STORAGE_KEY, JSON.stringify(next))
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

    persistCustomRules(next)
    setDraft(emptyRule)
  }

  function removeRule(id: string) {
    persistCustomRules(customRules.filter((rule) => rule.id !== id))
  }

  function togglePack(id: string) {
    setSelectedPacks((current) =>
      current.includes(id) ? current.filter((item) => item !== id) : [...current, id]
    )
  }

  function saveDefaults() {
    window.localStorage.setItem(PREFERRED_FRAMEWORK_STORAGE_KEY, selectedFramework)
    window.localStorage.setItem(PREFERRED_PACKS_STORAGE_KEY, JSON.stringify(selectedPacks))
    setSavedMessage('Saved as your default New Scan starting point.')
    window.setTimeout(() => setSavedMessage(''), 2200)
  }

  const customRulePreview = useMemo(() => customRules.map((rule) => formatCustomRule(rule)), [customRules])
  const selectedFrameworkLabel = FRAMEWORK_OPTIONS.find((item) => item.id === selectedFramework)?.label || '—'

  return (
    <div className="mx-auto max-w-7xl space-y-6 py-6">
      <div className="flex flex-wrap items-start justify-between gap-4">
        <div>
          <p className="text-[11px] uppercase tracking-[0.2em] text-white/35">Frameworks & rules</p>
          <h1 className="mt-2 text-2xl font-semibold tracking-tight text-white">Framework configuration</h1>
          <p className="mt-2 max-w-2xl text-sm leading-6 text-white/45">
            Set the default framework and packs you want to start from in New Scan, then manage your reusable custom rule library.
          </p>
        </div>
        <div className="flex flex-wrap items-center gap-3">
          {savedMessage ? <span className="text-sm text-success">{savedMessage}</span> : null}
          <Button onClick={saveDefaults}>
            <Save className="h-4 w-4" />
            Save defaults
          </Button>
        </div>
      </div>

      <div className="grid gap-6 xl:grid-cols-[1.08fr_minmax(320px,0.92fr)]">
        <div className="space-y-4">
          <Section
            title="Frameworks"
            subtitle="Choose the framework that should be preselected for new scans."
            summary={selectedFrameworkLabel}
            open={openSection === 'frameworks'}
            onToggle={() => setOpenSection(openSection === 'frameworks' ? 'packs' : 'frameworks')}
          >
            <div className="grid gap-3 md:grid-cols-2">
              {FRAMEWORK_OPTIONS.map((framework) => {
                const active = selectedFramework === framework.id
                return (
                  <button
                    key={framework.id}
                    type="button"
                    onClick={() => setSelectedFramework(framework.id)}
                    className={`rounded-3xl border p-5 text-left transition ${active ? 'border-info/30 bg-info/10' : 'border-white/8 bg-panelAlt/70 hover:bg-white/[0.03]'}`}
                  >
                    <div className="flex items-center justify-between gap-3">
                      <p className="text-sm font-medium text-white">{framework.label}</p>
                      {active ? <span className="rounded-full border border-info/20 bg-info/10 px-2.5 py-1 text-[11px] text-info">Selected</span> : null}
                    </div>
                    <p className="mt-3 text-sm leading-6 text-white/45">{framework.description}</p>
                  </button>
                )
              })}
            </div>
          </Section>

          <Section
            title="Packs"
            subtitle="Pick the packs that should be available by default in New Scan. Expand a pack only when you want to review its rules."
            summary={`${selectedPacks.length} selected`}
            open={openSection === 'packs'}
            onToggle={() => setOpenSection(openSection === 'packs' ? 'custom' : 'packs')}
          >
            <div className="space-y-3">
              {PACK_LIBRARY.map((pack) => {
                const active = selectedPacks.includes(pack.id)
                const expanded = expandedPackId === pack.id
                return (
                  <div key={pack.id} className={`rounded-3xl border p-4 transition ${active ? 'border-info/30 bg-info/10' : 'border-white/8 bg-panelAlt/70'}`}>
                    <div className="flex flex-wrap items-start justify-between gap-3">
                      <div>
                        <div className="flex flex-wrap items-center gap-2">
                          <p className="text-sm font-medium text-white">{pack.name}</p>
                          {pack.audience ? <span className="rounded-full border border-white/10 bg-white/[0.03] px-2.5 py-1 text-[11px] text-white/45">{pack.audience}</span> : null}
                          {active ? <span className="rounded-full border border-info/20 bg-info/10 px-2.5 py-1 text-[11px] text-info">Selected</span> : null}
                        </div>
                        <p className="mt-2 text-sm leading-6 text-white/45">{pack.description}</p>
                      </div>
                      <div className="flex items-center gap-2">
                        <button
                          type="button"
                          onClick={() => setExpandedPackId(expanded ? null : pack.id)}
                          className="inline-flex h-10 items-center gap-2 rounded-xl border border-white/10 px-4 text-sm text-white/70 transition hover:bg-white/[0.03] hover:text-white"
                        >
                          Rules
                          {expanded ? <ChevronUp className="h-4 w-4" /> : <ChevronDown className="h-4 w-4" />}
                        </button>
                        <button
                          type="button"
                          onClick={() => togglePack(pack.id)}
                          className={`inline-flex h-10 items-center rounded-xl px-4 text-sm font-medium transition ${active ? 'border border-white/10 bg-white text-black hover:bg-white/90' : 'border border-white/10 bg-white/[0.04] text-white hover:bg-white/[0.08]'}`}
                        >
                          {active ? 'Selected' : 'Select pack'}
                        </button>
                      </div>
                    </div>
                    {expanded ? (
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
                    ) : null}
                  </div>
                )
              })}
            </div>

            <div className="rounded-2xl border border-white/8 bg-panelAlt/70 px-4 py-4 text-sm text-white/45">
              Additional checks such as {ADDITIONAL_CHECKS.slice(0, 3).map((item) => item.name).join(', ')} can still be chosen per scan inside New Scan.
            </div>
          </Section>

          <Section
            title="Custom rule library"
            subtitle="Create reusable company-specific rules. These are stored in your local browser and can be selected per scan in New Scan."
            summary={`${customRules.length} saved`}
            open={openSection === 'custom'}
            onToggle={() => setOpenSection(openSection === 'custom' ? 'frameworks' : 'custom')}
          >
            <div className="rounded-2xl border border-white/8 bg-panelAlt/70 px-4 py-4 text-sm leading-6 text-white/45">
              Custom rules are not applied automatically. They become selectable options in New Scan so you can include or exclude them per submission.
            </div>

            <div className="space-y-2">
              <label className="flex items-center gap-2 text-sm font-medium text-white">
                Rule title
                <InfoHint content="A short name that explains the policy or behavior you want to detect. This rule will appear as a selectable option in New Scan." />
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
                  <InfoHint content="A short grouping like outbound_comms, payroll_change, command_exec, or pii_access." />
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
                <InfoHint content="Describe the condition, capability, or unsafe behavior that should trigger this rule during the scan." />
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
                <InfoHint content="Explain the change the team should make to resolve the issue if the rule is triggered." />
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

            <div className="space-y-3">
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
            </div>
          </Section>
        </div>

        <div className="space-y-6">
          <Card>
            <CardContent className="space-y-3 p-5">
              {[
                ['Default framework', selectedFrameworkLabel],
                ['Selected packs', String(selectedPacks.length)],
                ['Custom rules saved', String(customRules.length)]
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
                'Defaults saved here appear as the starting point in New Scan.',
                'Packs are defaults only. Individual rule selection still happens during the scan setup.',
                'Custom rules are now optional and can be picked or unpicked per scan.',
                'Use New Scan to choose the final pack rules, additional checks, and custom rules to include.'
              ].map((item) => (
                <div key={item} className="flex items-start gap-3 rounded-2xl border border-white/8 bg-panelAlt/75 px-4 py-3">
                  <ArrowRight className="mt-0.5 h-4 w-4 flex-shrink-0 text-white/35" />
                  <span>{item}</span>
                </div>
              ))}
            </CardContent>
          </Card>

          <Link href="/submit" className="inline-flex h-11 items-center gap-2 rounded-xl border border-white/10 bg-white px-5 text-sm font-medium text-black transition hover:bg-white/90">
            Open New Scan
            <ArrowRight className="h-4 w-4" />
          </Link>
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

const CUSTOM_RULES_STORAGE_KEY = 'verun.customRules'
const PREFERRED_FRAMEWORK_STORAGE_KEY = 'verun.preferredFramework'
const PREFERRED_PACKS_STORAGE_KEY = 'verun.preferredPacks'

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

function buildRuleSelectionForPacks(packIds: string[]) {
  return Object.fromEntries(
    PACK_LIBRARY.filter((pack) => packIds.includes(pack.id)).map((pack) => [pack.id, pack.rules.map((rule) => rule.id)])
  )
}

export function SubmitPageClient() {
  const router = useRouter()
  const [form, setForm] = useState<ScanCreatePayload>(DEMO_TEMPLATE)
  const [submitting, setSubmitting] = useState(false)
  const [progress, setProgress] = useState(0)
  const [error, setError] = useState<string | null>(null)
  const [savedCustomRules, setSavedCustomRules] = useState<CustomRuleDraft[]>([])
  const [selectedCustomRuleIds, setSelectedCustomRuleIds] = useState<string[]>([])
  const [selectedRulesByPack, setSelectedRulesByPack] = useState<Record<string, string[]>>(() => buildRuleSelectionForPacks(DEMO_TEMPLATE.selected_packs))
  const [openSection, setOpenSection] = useState<'basics' | 'architecture' | 'capabilities' | 'packs' | 'data'>('basics')

  useEffect(() => {
    const rawRules = window.localStorage.getItem(CUSTOM_RULES_STORAGE_KEY)
    const preferredFramework = window.localStorage.getItem(PREFERRED_FRAMEWORK_STORAGE_KEY)
    const preferredPacksRaw = window.localStorage.getItem(PREFERRED_PACKS_STORAGE_KEY)

    let nextCustomRules: CustomRuleDraft[] = []
    if (rawRules) {
      try {
        nextCustomRules = JSON.parse(rawRules) as CustomRuleDraft[]
        setSavedCustomRules(nextCustomRules)
      } catch {
        // ignore
      }
    }

    let preferredPacks = DEMO_TEMPLATE.selected_packs
    if (preferredPacksRaw) {
      try {
        const parsed = JSON.parse(preferredPacksRaw) as string[]
        if (Array.isArray(parsed) && parsed.length) {
          preferredPacks = parsed
        }
      } catch {
        // ignore
      }
    }

    setForm({
      ...DEMO_TEMPLATE,
      framework: preferredFramework || DEMO_TEMPLATE.framework,
      selected_packs: preferredPacks
    })
    setSelectedRulesByPack(buildRuleSelectionForPacks(preferredPacks))
    setSelectedCustomRuleIds([])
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

  function toggleCustomRule(id: string) {
    setSelectedCustomRuleIds((current) =>
      current.includes(id) ? current.filter((item) => item !== id) : [...current, id]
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

      const selectedCustomRules = savedCustomRules
        .filter((rule) => selectedCustomRuleIds.includes(rule.id))
        .map(formatCustomRule)

      const payload: ScanCreatePayload = {
        ...form,
        model: form.models[0] || form.model,
        custom_rules: [...selectedCustomRules, ...packSelectionOverrides]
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
            Build the manifest in sections, choose only the rules you want, and launch a fresh scan into the report flow.
          </p>
        </div>
        <Button variant="secondary" onClick={() => {
          setForm(DEMO_TEMPLATE)
          setSelectedRulesByPack(buildRuleSelectionForPacks(DEMO_TEMPLATE.selected_packs))
          setSelectedCustomRuleIds([])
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
                <FieldLabel label="Agent name" info="Use the product or workflow name that reviewers will recognize." />
                <input
                  value={form.name}
                  onChange={(event) => update('name', event.target.value)}
                  className="h-11 w-full rounded-2xl border border-white/10 bg-panelAlt px-4 text-sm text-white outline-none"
                />
              </div>
              <div className="space-y-2">
                <FieldLabel label="Version" info="Track the exact release being reviewed so rescans and approvals stay aligned." />
                <input
                  value={form.version}
                  onChange={(event) => update('version', event.target.value)}
                  className="h-11 w-full rounded-2xl border border-white/10 bg-panelAlt px-4 text-sm text-white outline-none"
                />
              </div>
              <div className="space-y-2">
                <FieldLabel label="Author" info="Person or team responsible for this manifest and remediation follow-up." />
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
                <FieldLabel label="Framework" info="Pick the orchestration framework used to build the agent. Defaults can be managed in Frameworks." />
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
            subtitle="Select packs, add optional checks, and choose only the custom rules you want to include in this scan."
            summary={`${form.selected_packs.length} packs · ${form.selected_extra_rules.length} additional checks · ${selectedCustomRuleIds.length} custom rules selected`}
            open={openSection === 'packs'}
            onToggle={() => setOpenSection(openSection === 'packs' ? 'data' : 'packs')}
          >
            <div className="space-y-3">
              <FieldLabel label="Rule packs" info="Pick one or more packs, then expand them to uncheck specific rules you do not want included." />
              <PackSelector
                selected={form.selected_packs}
                selectedRulesByPack={selectedRulesByPack}
                onTogglePack={togglePack}
                onToggleRule={togglePackRule}
              />
            </div>

            <div className="space-y-3">
              <FieldLabel label="Additional checks" info="Optional overlays for stricter review. These replace the earlier vague “Extra rules” label." />
              <AdditionalChecksSelector selected={form.selected_extra_rules} onToggle={toggleAdditionalCheck} />
            </div>

            <div className="space-y-3">
              <div className="flex flex-wrap items-center justify-between gap-3">
                <FieldLabel label="Custom rules" info="Choose which custom rules to include in this specific scan. Nothing is selected by default." />
                <Link href="/frameworks" className="inline-flex h-10 items-center gap-2 rounded-xl border border-white/10 px-4 text-sm text-white/70 transition hover:bg-white/[0.03] hover:text-white">
                  Manage custom rule library
                  <ArrowRight className="h-4 w-4" />
                </Link>
              </div>
              <div className="rounded-3xl border border-white/8 bg-panelAlt/70 p-4">
                {!savedCustomRules.length ? (
                  <p className="text-sm text-white/45">No custom rules saved yet.</p>
                ) : (
                  <div className="space-y-3">
                    {savedCustomRules.map((rule) => {
                      const active = selectedCustomRuleIds.includes(rule.id)
                      return (
                        <label key={rule.id} className={`block rounded-2xl border p-4 transition ${active ? 'border-info/20 bg-background/75' : 'border-white/8 bg-background/55'}`}>
                          <div className="flex items-start gap-3">
                            <input
                              type="checkbox"
                              checked={active}
                              onChange={() => toggleCustomRule(rule.id)}
                              className="mt-0.5 rounded border-white/10 bg-panelAlt"
                            />
                            <div>
                              <div className="flex flex-wrap items-center gap-2">
                                <p className="text-sm font-medium text-white">{rule.title}</p>
                                <span className="rounded-full border border-white/10 bg-white/[0.03] px-2.5 py-1 text-[11px] text-white/45">{rule.severity}</span>
                                <span className="rounded-full border border-white/10 bg-white/[0.03] px-2.5 py-1 text-[11px] text-white/45">{rule.category}</span>
                              </div>
                              <p className="mt-2 text-sm leading-6 text-white/45">{rule.detection}</p>
                            </div>
                          </div>
                        </label>
                      )
                    })}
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
                ['Custom rules selected', String(selectedCustomRuleIds.length)]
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
                'Defaults for framework and packs come from Frameworks, but you can still change everything here.',
                'Packs are selectable and each pack can have specific rules unchecked.',
                'Custom rules are optional and are no longer applied automatically.',
                'The scan payload includes only the custom rules and pack-rule overrides you actually selected.'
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

echo "Batch 4.3 files written."
