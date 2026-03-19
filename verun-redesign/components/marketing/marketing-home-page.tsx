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
