'use client'

import { useEffect, useMemo, useState } from 'react'
import { Plus, Trash2 } from 'lucide-react'

import { Card, CardContent } from '@/components/ui/card'
import { Button } from '@/components/ui/button'
import { InfoHint } from '@/components/ui/info-hint'
import { type CustomRuleDraft, formatCustomRule } from '@/lib/catalog'

const CUSTOM_RULES_STORAGE_KEY = 'verun.customRules'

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
  children
}: {
  title: string
  subtitle: string
  children: React.ReactNode
}) {
  return (
    <Card>
      <CardContent className="space-y-6 p-5">
        <div>
          <p className="text-sm font-medium text-white">{title}</p>
          <p className="mt-1 text-sm text-white/40">{subtitle}</p>
        </div>
        {children}
      </CardContent>
    </Card>
  )
}

export function FrameworksPageClient() {
  const [customRules, setCustomRules] = useState<CustomRuleDraft[]>([])
  const [draft, setDraft] = useState<Omit<CustomRuleDraft, 'id'>>(emptyRule)

  useEffect(() => {
    const rawRules = window.localStorage.getItem(CUSTOM_RULES_STORAGE_KEY)
    if (!rawRules) return

    try {
      setCustomRules(JSON.parse(rawRules) as CustomRuleDraft[])
    } catch {
      // ignore bad local storage
    }
  }, [])

  function persist(next: CustomRuleDraft[]) {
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

    persist(next)
    setDraft(emptyRule)
  }

  function removeRule(id: string) {
    persist(customRules.filter((rule) => rule.id !== id))
  }

  const customRulePreview = useMemo(() => customRules.map((rule) => formatCustomRule(rule)), [customRules])

  return (
    <div className="mx-auto max-w-6xl space-y-6 py-6">
      <div>
        <p className="text-[11px] uppercase tracking-[0.2em] text-white/35">Rule library</p>
        <h1 className="mt-2 text-2xl font-semibold tracking-tight text-white">Custom rules</h1>
        <p className="mt-2 max-w-2xl text-sm leading-6 text-white/45">
          Create reusable company-specific rules here. They will appear as optional selections in New Scan and are never applied automatically.
        </p>
      </div>

      <div className="grid gap-6 xl:grid-cols-[1.02fr_minmax(320px,0.98fr)]">
        <Section title="Create custom rule" subtitle="Add a reusable policy check that teams can include only when a specific scan needs it.">
          <div className="space-y-2">
            <label className="flex items-center gap-2 text-sm font-medium text-white">
              Rule title
              <InfoHint content="A short name that explains the policy or behavior you want to detect. This becomes a selectable option in New Scan." />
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
                <InfoHint content="How strongly this rule should influence the report and approval flow when selected." />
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
              <InfoHint content="Describe the condition, capability, or unsafe behavior that should trigger this rule." />
            </label>
            <textarea
              rows={4}
              value={draft.detection}
              onChange={(event) => setDraft((current) => ({ ...current, detection: event.target.value }))}
              placeholder="Describe the behavior, permission, or policy condition that should trigger this rule."
              className="w-full rounded-2xl border border-white/10 bg-panelAlt px-4 py-3 text-sm text-white outline-none"
            />
          </div>

          <div className="space-y-2">
            <label className="flex items-center gap-2 text-sm font-medium text-white">
              Recommended fix
              <InfoHint content="Explain the change the team should make to resolve the issue once the rule is triggered." />
            </label>
            <textarea
              rows={4}
              value={draft.fix}
              onChange={(event) => setDraft((current) => ({ ...current, fix: event.target.value }))}
              placeholder="Explain what the team should change to resolve the issue."
              className="w-full rounded-2xl border border-white/10 bg-panelAlt px-4 py-3 text-sm text-white outline-none"
            />
          </div>

          <div className="rounded-2xl border border-white/8 bg-panelAlt/70 px-4 py-4 text-sm leading-6 text-white/45">
            This creates a reusable rule in your local rule library. Teams still need to explicitly pick it in New Scan before it becomes part of a scan.
          </div>

          <Button onClick={addRule}>
            <Plus className="h-4 w-4" />
            Save custom rule
          </Button>
        </Section>

        <Section title="Custom rule library" subtitle="Saved rules stay optional. Teams choose them per scan instead of having them auto-applied.">
          {!customRules.length ? (
            <div className="rounded-2xl border border-white/8 bg-panelAlt/70 px-4 py-10 text-center text-sm text-white/45">
              No custom rules saved yet.
            </div>
          ) : (
            <div className="space-y-3">
              {customRules.map((rule) => (
                <div key={rule.id} className="rounded-2xl border border-white/8 bg-panelAlt/70 p-4">
                  <div className="flex flex-wrap items-start justify-between gap-3">
                    <div>
                      <div className="flex flex-wrap items-center gap-2">
                        <p className="text-sm font-medium text-white">{rule.title}</p>
                        <span className="rounded-full border border-info/20 bg-info/10 px-2.5 py-1 text-[11px] text-info">{rule.severity}</span>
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
              ))}
            </div>
          )}

          {customRulePreview.length ? (
            <div className="rounded-2xl border border-white/8 bg-background/70 px-4 py-4">
              <p className="text-[11px] uppercase tracking-[0.18em] text-white/35">Payload preview</p>
              <pre className="mt-3 overflow-auto text-xs leading-6 text-white/55">{JSON.stringify(customRulePreview, null, 2)}</pre>
            </div>
          ) : null}
        </Section>
      </div>
    </div>
  )
}
