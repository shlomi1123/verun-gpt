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
