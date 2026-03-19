#!/usr/bin/env bash
set -euo pipefail

ROOT="${1:-.}"
cd "$ROOT"

cat > ".env.example" <<'EOF'
NEXT_PUBLIC_CLERK_PUBLISHABLE_KEY=pk_test_replace_me
CLERK_SECRET_KEY=sk_test_replace_me
NEXT_PUBLIC_CLERK_SIGN_IN_URL=/sign-in
NEXT_PUBLIC_CLERK_SIGN_UP_URL=/sign-up
NEXT_PUBLIC_APP_URL=http://localhost:3000
NEXT_PUBLIC_API_BASE_URL=http://localhost:8000
EOF

cat > "README.md" <<'EOF'
# Verun Frontend Redesign — Batch 1

This repository is the first structured frontend rewrite for Verun.

Included in Batch 1:
- new app shell
- protected dashboard experience
- reusable UI primitives
- dashboard data hook and API layer
- route scaffolding for upcoming pages
- docs for audit, folder structure, implementation plan, backend contracts, and run checklist

## Quick start

1. Copy `.env.example` to `.env.local`
2. Add fresh Clerk and API values
3. Install dependencies
4. Run the app

```bash
npm install
npm run dev
```

## Important

Rotate any previously exposed secrets before using this repo.
EOF

mkdir -p "app/(app)/api-keys"
cat > "app/(app)/api-keys/page.tsx" <<'EOF'
import { ComingSoon } from '@/components/placeholders/coming-soon'

export default function ApiKeysPage() {
  return (
    <ComingSoon
      eyebrow="API access"
      title="API Keys"
      description="This route is scaffolded for Batch 3. The redesigned key management surface will live here."
    />
  )
}
EOF

mkdir -p "app/(app)/approvals"
cat > "app/(app)/approvals/page.tsx" <<'EOF'
import { ComingSoon } from '@/components/placeholders/coming-soon'

export default function ApprovalsPage() {
  return (
    <ComingSoon
      eyebrow="Review queue"
      title="Approvals"
      description="This route is scaffolded for Batch 3. The redesigned approvals queue and decision flow will live here."
    />
  )
}
EOF

mkdir -p "app/(app)/dashboard"
cat > "app/(app)/dashboard/page.tsx" <<'EOF'
import { DashboardPageClient } from '@/components/dashboard/dashboard-page-client'

export default function DashboardPage() {
  return <DashboardPageClient />
}
EOF

mkdir -p "app/(app)/demo"
cat > "app/(app)/demo/page.tsx" <<'EOF'
import { ComingSoon } from '@/components/placeholders/coming-soon'

export default function DemoPage() {
  return (
    <ComingSoon
      eyebrow="Public experience"
      title="Demo"
      description="This route is scaffolded for Batch 4. The redesigned public demo flow will live here."
    />
  )
}
EOF

mkdir -p "app/(app)/frameworks"
cat > "app/(app)/frameworks/page.tsx" <<'EOF'
import { ComingSoon } from '@/components/placeholders/coming-soon'

export default function FrameworksPage() {
  return (
    <ComingSoon
      eyebrow="Detection packs"
      title="Frameworks"
      description="This route is scaffolded for a later batch. The framework and custom rulepack management surface will live here."
    />
  )
}
EOF

mkdir -p "app/(app)"
cat > "app/(app)/layout.tsx" <<'EOF'
import type { ReactNode } from 'react'
import { auth } from '@clerk/nextjs/server'
import { redirect } from 'next/navigation'

import { AppShell } from '@/components/app/app-shell'

export default async function ProtectedLayout({ children }: { children: ReactNode }) {
  const { userId } = await auth()

  if (!userId) {
    redirect('/sign-in')
  }

  return <AppShell>{children}</AppShell>
}
EOF

mkdir -p "app/(app)/report/[id]"
cat > "app/(app)/report/[id]/page.tsx" <<'EOF'
import { ComingSoon } from '@/components/placeholders/coming-soon'

export default async function ReportPlaceholderPage({ params }: { params: Promise<{ id: string }> }) {
  const { id } = await params

  return (
    <ComingSoon
      eyebrow="Scan details"
      title={`Report ${id}`}
      description="This route is scaffolded for Batch 2. The redesigned report experience will live here."
    />
  )
}
EOF

mkdir -p "app/(app)/submit"
cat > "app/(app)/submit/page.tsx" <<'EOF'
import { ComingSoon } from '@/components/placeholders/coming-soon'

export default function SubmitPage() {
  return (
    <ComingSoon
      eyebrow="Scan pipeline"
      title="Submit"
      description="This route is scaffolded for Batch 4. The redesigned submit flow will live here."
    />
  )
}
EOF

mkdir -p "app"
cat > "app/globals.css" <<'EOF'
@tailwind base;
@tailwind components;
@tailwind utilities;

:root {
  color-scheme: dark;
}

html {
  height: 100%;
  background: #07090d;
}

body {
  min-height: 100%;
  background:
    radial-gradient(circle at top, rgba(73, 132, 255, 0.14), transparent 28%),
    linear-gradient(180deg, #07090d 0%, #090c12 36%, #06080d 100%);
  color: #f5f7fb;
  font-feature-settings: 'cv02', 'cv03', 'cv04', 'cv11';
}

* {
  border-color: rgba(255, 255, 255, 0.08);
}

::selection {
  background: rgba(103, 153, 255, 0.3);
  color: #ffffff;
}

@layer base {
  body {
    @apply antialiased;
  }

  a {
    @apply text-inherit no-underline;
  }
}

@layer utilities {
  .surface-mask {
    mask-image: linear-gradient(to bottom, rgba(0, 0, 0, 1), rgba(0, 0, 0, 0.82));
  }
}
EOF

cat > "app/layout.tsx" <<'EOF'
import type { Metadata } from 'next'
import { ClerkProvider } from '@clerk/nextjs'
import { Inter, IBM_Plex_Mono } from 'next/font/google'

import './globals.css'

const inter = Inter({
  subsets: ['latin'],
  variable: '--font-sans'
})

const plexMono = IBM_Plex_Mono({
  subsets: ['latin'],
  weight: ['400', '500'],
  variable: '--font-mono'
})

export const metadata: Metadata = {
  title: 'Verun',
  description: 'Compliance and deployment readiness for AI agents'
}

export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <ClerkProvider>
      <html lang="en" suppressHydrationWarning>
        <body className={`${inter.variable} ${plexMono.variable} font-sans text-white`}>{children}</body>
      </html>
    </ClerkProvider>
  )
}
EOF

cat > "app/page.tsx" <<'EOF'
import { redirect } from 'next/navigation'
import { auth } from '@clerk/nextjs/server'

export default async function HomePage() {
  const { userId } = await auth()

  if (userId) {
    redirect('/dashboard')
  }

  redirect('/sign-in')
}
EOF

mkdir -p "components/app"
cat > "components/app/app-header.tsx" <<'EOF'
'use client'

import Link from 'next/link'
import { UserButton, useOrganization, useUser } from '@clerk/nextjs'
import { Building2, Search } from 'lucide-react'

export function AppHeader() {
  const { organization } = useOrganization()
  const { user } = useUser()

  return (
    <header className="sticky top-0 z-30 border-b border-white/6 bg-background/80 backdrop-blur-xl">
      <div className="flex h-16 items-center justify-between gap-4 px-5 lg:px-8">
        <div className="flex min-w-0 items-center gap-3">
          <div className="hidden items-center gap-2 rounded-xl border border-white/8 bg-white/[0.03] px-3 py-2 text-sm text-white/45 lg:flex">
            <Search className="h-4 w-4" />
            <span>Search scans, agents, approvals…</span>
          </div>
        </div>

        <div className="flex items-center gap-3">
          <Link
            href="/submit"
            className="hidden rounded-xl border border-white/10 bg-white/[0.04] px-3.5 py-2 text-sm text-white/75 transition hover:bg-white/[0.08] hover:text-white sm:inline-flex"
          >
            New scan
          </Link>

          <div className="hidden items-center gap-2 rounded-xl border border-white/8 bg-white/[0.03] px-3 py-2 sm:flex">
            <Building2 className="h-4 w-4 text-white/35" />
            <div className="min-w-0">
              <p className="truncate text-xs uppercase tracking-[0.18em] text-white/30">Workspace</p>
              <p className="truncate text-sm text-white/75">{organization?.name || user?.firstName || 'Personal workspace'}</p>
            </div>
          </div>

          <UserButton
            appearance={{
              elements: {
                avatarBox: 'h-9 w-9 rounded-xl ring-1 ring-white/10'
              }
            }}
          />
        </div>
      </div>
    </header>
  )
}
EOF

cat > "components/app/app-shell.tsx" <<'EOF'
import type { ReactNode } from 'react'

import { AppHeader } from '@/components/app/app-header'
import { AppSidebar } from '@/components/app/app-sidebar'

export function AppShell({ children }: { children: ReactNode }) {
  return (
    <div className="min-h-screen bg-background text-white">
      <div className="flex min-h-screen">
        <AppSidebar />
        <div className="flex min-h-screen min-w-0 flex-1 flex-col">
          <AppHeader />
          <main className="flex-1 px-5 pb-8 pt-6 lg:px-8">{children}</main>
        </div>
      </div>
    </div>
  )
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
              <p className="text-xs uppercase tracking-[0.18em] text-white/30">Batch 1</p>
              <p className="mt-1 text-sm text-white/75">Shell + dashboard</p>
            </div>
          </div>
          <p className="mt-4 text-sm leading-6 text-white/45">
            The app shell and dashboard are rebuilt first, with the remaining product surfaces scaffolded for the next batches.
          </p>
        </div>
      </div>
    </aside>
  )
}
EOF

mkdir -p "components/dashboard"
cat > "components/dashboard/dashboard-empty-state.tsx" <<'EOF'
import Link from 'next/link'
import { ArrowRight, FileSearch } from 'lucide-react'

import { Card, CardContent } from '@/components/ui/card'

export function DashboardEmptyState() {
  return (
    <Card>
      <CardContent className="flex flex-col items-center justify-center px-6 py-16 text-center">
        <div className="flex h-14 w-14 items-center justify-center rounded-3xl border border-white/10 bg-white/[0.04]">
          <FileSearch className="h-6 w-6 text-white/70" />
        </div>
        <h3 className="mt-6 text-xl font-semibold text-white">No scans yet</h3>
        <p className="mt-3 max-w-md text-sm leading-6 text-white/45">
          Start your first agent review to generate compliance scores, remediation guidance, and deployment recommendations.
        </p>
        <Link
          href="/submit"
          className="mt-6 inline-flex items-center gap-2 rounded-xl border border-white/10 bg-white/[0.05] px-4 py-2.5 text-sm font-medium text-white transition hover:bg-white/[0.08]"
        >
          Create first scan
          <ArrowRight className="h-4 w-4" />
        </Link>
      </CardContent>
    </Card>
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
          <p className="text-[11px] uppercase tracking-[0.2em] text-white/35">Batch 1 redesign</p>
          <h1 className="mt-2 text-2xl font-semibold tracking-tight text-white sm:text-3xl">Compliance command center</h1>
          <p className="mt-3 max-w-2xl text-sm leading-6 text-white/45 sm:text-base">
            Review agent scans, watch deployment risk move in real time, and jump directly into the detailed report flow.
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
              <p className="text-xs uppercase tracking-[0.18em] text-white/35">What changed</p>
              <p className="mt-3 text-sm leading-6 text-white/50">
                Batch 1 centralizes the dashboard into reusable primitives and a protected shell so future report, approvals, and API key flows can share the same product language.
              </p>
            </div>
          </CardContent>
        </Card>
      </section>
    </div>
  )
}
EOF

cat > "components/dashboard/metric-card.tsx" <<'EOF'
import type { LucideIcon } from 'lucide-react'

import { Card, CardContent } from '@/components/ui/card'
import { cn } from '@/lib/utils'

type MetricCardProps = {
  title: string
  value: number
  description: string
  icon: LucideIcon
  tone?: 'default' | 'danger'
  loading?: boolean
}

export function MetricCard({ title, value, description, icon: Icon, tone = 'default', loading }: MetricCardProps) {
  return (
    <Card>
      <CardContent className="p-5">
        <div className="flex items-start justify-between gap-3">
          <div>
            <p className="text-[11px] uppercase tracking-[0.2em] text-white/35">{title}</p>
            <div className="mt-4 h-10">
              {loading ? (
                <div className="h-10 w-16 animate-pulse rounded-xl bg-white/[0.06]" />
              ) : (
                <p className="text-3xl font-semibold tracking-tight text-white">{value}</p>
              )}
            </div>
          </div>
          <div
            className={cn(
              'flex h-11 w-11 items-center justify-center rounded-2xl border bg-white/[0.03]',
              tone === 'danger' ? 'border-danger/20 text-danger' : 'border-white/10 text-white/70'
            )}
          >
            <Icon className="h-5 w-5" />
          </div>
        </div>
        <p className="mt-4 text-sm leading-6 text-white/45">{description}</p>
      </CardContent>
    </Card>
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
                      <div>
                        <p className="text-sm font-medium text-white">{scan.agent_name || 'Untitled agent'}</p>
                        <p className="mt-1 text-sm text-white/35">{scan.id}</p>
                      </div>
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

cat > "components/dashboard/score-ring.tsx" <<'EOF'
import { clampScore, getRiskTone } from '@/lib/utils'

export function ScoreRing({ score }: { score: number }) {
  const normalized = clampScore(score)
  const radius = 16
  const circumference = 2 * Math.PI * radius
  const offset = circumference - (normalized / 100) * circumference
  const tone = getRiskTone(normalized)

  return (
    <div className="relative h-10 w-10">
      <svg viewBox="0 0 40 40" className="h-10 w-10 -rotate-90">
        <circle cx="20" cy="20" r={radius} fill="none" stroke="rgba(255,255,255,0.08)" strokeWidth="4" />
        <circle
          cx="20"
          cy="20"
          r={radius}
          fill="none"
          stroke="currentColor"
          strokeWidth="4"
          strokeDasharray={circumference}
          strokeDashoffset={offset}
          strokeLinecap="round"
          className={tone.ring}
        />
      </svg>
      <div className="absolute inset-0 flex items-center justify-center text-[10px] font-medium text-white/80">{normalized}</div>
    </div>
  )
}
EOF

mkdir -p "components/placeholders"
cat > "components/placeholders/coming-soon.tsx" <<'EOF'
import { Sparkles } from 'lucide-react'

import { Card, CardContent } from '@/components/ui/card'

export function ComingSoon({
  eyebrow,
  title,
  description
}: {
  eyebrow: string
  title: string
  description: string
}) {
  return (
    <Card>
      <CardContent className="flex min-h-[360px] flex-col items-center justify-center px-6 py-16 text-center">
        <div className="flex h-14 w-14 items-center justify-center rounded-3xl border border-white/10 bg-white/[0.04]">
          <Sparkles className="h-6 w-6 text-white/70" />
        </div>
        <p className="mt-6 text-[11px] uppercase tracking-[0.22em] text-white/35">{eyebrow}</p>
        <h1 className="mt-3 text-2xl font-semibold text-white">{title}</h1>
        <p className="mt-4 max-w-xl text-sm leading-6 text-white/45">{description}</p>
      </CardContent>
    </Card>
  )
}
EOF

mkdir -p "components/ui"
cat > "components/ui/button.tsx" <<'EOF'
import Link, { type LinkProps } from 'next/link'
import { forwardRef, type ButtonHTMLAttributes, type ReactNode } from 'react'

import { cn } from '@/lib/utils'

type ButtonVariant = 'primary' | 'secondary' | 'ghost' | 'danger'
type ButtonSize = 'sm' | 'md'

const variants: Record<ButtonVariant, string> = {
  primary: 'border border-white/10 bg-white text-black hover:bg-white/90',
  secondary: 'border border-white/10 bg-white/[0.05] text-white hover:bg-white/[0.08]',
  ghost: 'border border-white/10 bg-transparent text-white/70 hover:bg-white/[0.04] hover:text-white',
  danger: 'border border-danger/20 bg-danger/10 text-danger hover:bg-danger/15'
}

const sizes: Record<ButtonSize, string> = {
  sm: 'h-9 rounded-xl px-3.5 text-sm',
  md: 'h-10 rounded-xl px-4 text-sm'
}

export interface ButtonProps extends ButtonHTMLAttributes<HTMLButtonElement> {
  variant?: ButtonVariant
  size?: ButtonSize
  children: ReactNode
}

export const Button = forwardRef<HTMLButtonElement, ButtonProps>(function Button(
  { className, variant = 'primary', size = 'md', type = 'button', children, ...props },
  ref
) {
  return (
    <button
      ref={ref}
      type={type}
      className={cn(
        'inline-flex items-center justify-center gap-2 font-medium transition disabled:cursor-not-allowed disabled:opacity-50',
        variants[variant],
        sizes[size],
        className
      )}
      {...props}
    >
      {children}
    </button>
  )
})

export function ButtonLink({
  href,
  children,
  className,
  variant = 'primary',
  size = 'md',
  ...props
}: LinkProps & {
  children: ReactNode
  className?: string
  variant?: ButtonVariant
  size?: ButtonSize
}) {
  return (
    <Link
      href={href}
      className={cn(
        'inline-flex items-center justify-center gap-2 font-medium transition',
        variants[variant],
        sizes[size],
        className
      )}
      {...props}
    >
      {children}
    </Link>
  )
}
EOF

cat > "components/ui/card.tsx" <<'EOF'
import type { HTMLAttributes, ReactNode } from 'react'

import { cn } from '@/lib/utils'

export function Card({ className, children, ...props }: HTMLAttributes<HTMLDivElement> & { children: ReactNode }) {
  return (
    <div
      className={cn(
        'rounded-3xl border border-white/8 bg-panel shadow-panel backdrop-blur-xl',
        className
      )}
      {...props}
    >
      {children}
    </div>
  )
}

export function CardHeader({ className, children, ...props }: HTMLAttributes<HTMLDivElement> & { children: ReactNode }) {
  return (
    <div className={cn('flex items-center justify-between gap-4 px-5 py-4', className)} {...props}>
      {children}
    </div>
  )
}

export function CardContent({ className, children, ...props }: HTMLAttributes<HTMLDivElement> & { children: ReactNode }) {
  return (
    <div className={cn('px-5 py-4', className)} {...props}>
      {children}
    </div>
  )
}
EOF

cat > "components/ui/status-badge.tsx" <<'EOF'
import { cn, getRiskTone, titleCase } from '@/lib/utils'

export function StatusBadge({ score, level }: { score: number; level?: string | null }) {
  const tone = getRiskTone(score, level)

  return (
    <span
      className={cn(
        'inline-flex items-center gap-2 rounded-full border px-2.5 py-1 text-xs font-medium uppercase tracking-[0.16em]',
        tone.badge
      )}
    >
      <span className={cn('h-2 w-2 rounded-full', tone.dot)} />
      {level ? titleCase(level) : tone.label}
    </span>
  )
}
EOF

mkdir -p "docs"
cat > "docs/backend-contracts.md" <<'EOF'
# Backend contracts used in Batch 1

The dashboard in Batch 1 is intentionally built around the backend already visible in the uploaded codebase.

## Endpoints used

### `GET /scans`
Query params:
- `org_id`
- `user_id`

Returns an array of scan summaries.

Expected shape:

```json
[
  {
    "id": "scan_123",
    "agent_name": "Support triage agent",
    "status": "completed",
    "risk_score": 82,
    "risk_level": "low",
    "recommendations": "...",
    "created_at": "2026-03-18T21:01:00",
    "completed_at": "2026-03-18T21:04:00"
  }
]
```

### `GET /stats`
Query params:
- `org_id`
- `user_id`

Expected shape:

```json
{
  "total_scans": 12,
  "completed_scans": 10,
  "avg_risk_score": 76.4,
  "risk_breakdown": {
    "critical": 1,
    "high": 2,
    "medium": 5,
    "low": 4
  }
}
```

### `DELETE /scans/{id}`
Deletes a scan row from the dashboard.

## Contract assumptions

- If `org_id` exists, it is preferred over `user_id`
- Dates may arrive without a trailing `Z`, so the frontend normalizes them before rendering relative time
- Risk level may be absent, so some UI states fall back to score-based thresholds
EOF

cat > "docs/batch-1-audit.md" <<'EOF'
# Batch 1 Audit

## What is wrong today

### 1. Structure
- multiple files are clearly misplaced
- root layout logic was previously found inside `middleware.ts`
- dashboard UI existed in a type declaration file
- report UI existed where package metadata should be
- the frontend export was not a trustworthy repo snapshot

### 2. UI consistency
- dark styling direction exists, but pages behave like separate mini-products
- spacing, cards, status treatments, and typography are inconsistent
- some screens rely on inline styles while others use utility classes

### 3. UX
- dashboard was functionally useful, but visually closer to an early admin panel
- information hierarchy was not clean enough for a premium developer tool
- shell, navigation, and page surfaces were not unified

### 4. Maintainability
- shell, fetch logic, row actions, visual presentation, and page state were mixed inside large page files
- shared primitives were limited
- route structure was not set up for growth

### 5. Component reuse
- repeated patterns existed across pages instead of reusable shell and UI primitives
- cards, badges, status logic, and tables were not standardized enough

### 6. State / data flow
- the dashboard carried too much responsibility in a single page component
- org/user scoping logic needed to be centralized in one place

## What Batch 1 solves
- introduces a clean App Router structure
- creates a protected shared app shell
- centralizes dashboard fetching in a hook
- standardizes cards, buttons, status badges, and score display
- creates route scaffolding for the next batches
EOF

cat > "docs/folder-structure.md" <<'EOF'
# Proposed folder structure

```text
app/
  layout.tsx
  page.tsx
  globals.css
  (app)/
    layout.tsx
    dashboard/page.tsx
    report/[id]/page.tsx
    approvals/page.tsx
    api-keys/page.tsx
    frameworks/page.tsx
    demo/page.tsx
    submit/page.tsx
components/
  app/
    app-shell.tsx
    app-header.tsx
    app-sidebar.tsx
  dashboard/
    dashboard-page-client.tsx
    dashboard-empty-state.tsx
    metric-card.tsx
    scan-table.tsx
    score-ring.tsx
  ui/
    button.tsx
    card.tsx
    status-badge.tsx
  placeholders/
    coming-soon.tsx
hooks/
  use-dashboard-data.ts
lib/
  api.ts
  config.ts
  types.ts
  utils.ts
docs/
  batch-1-audit.md
  folder-structure.md
  implementation-plan.md
  backend-contracts.md
  run-checklist.md
middleware.ts
```
EOF

cat > "docs/implementation-plan.md" <<'EOF'
# Implementation plan

## Batch 1
- clean repo structure
- shared shell
- dashboard redesign
- reusable UI primitives
- route scaffolding

## Batch 2
- full report redesign
- remediation, issues, sandbox, manifest, override flow
- report-specific data hook and components

## Batch 3
- approvals queue
- API key management
- decision workflows and secret UX

## Batch 4
- public/demo pages
- submit flow
- refined onboarding and public marketing layer
EOF

cat > "docs/run-checklist.md" <<'EOF'
# Run checklist

## Before running
- rotate any previously exposed Clerk secret keys
- create a fresh `.env.local` from `.env.example`
- verify your API base URL

## Install and run

```bash
npm install
npm run dev
```

## Validate
- sign in with Clerk
- open `/dashboard`
- verify scans load from `/scans`
- verify stats load from `/stats`
- open a scan row
- delete a scan and confirm the row disappears

## Deploy later
- add production Clerk keys
- update public app URL
- point frontend to production API base URL
EOF

mkdir -p "hooks"
cat > "hooks/use-dashboard-data.ts" <<'EOF'
'use client'

import { useCallback, useEffect, useState } from 'react'

import { deleteScan, fetchDashboardData } from '@/lib/api'
import type { DashboardStats, ScanSummary } from '@/lib/types'

export function useDashboardData({ userId, orgId }: { userId?: string; orgId?: string }) {
  const [scans, setScans] = useState<ScanSummary[]>([])
  const [stats, setStats] = useState<DashboardStats | null>(null)
  const [loading, setLoading] = useState(true)
  const [error, setError] = useState<string | null>(null)
  const [deletingId, setDeletingId] = useState<string | null>(null)

  const load = useCallback(async () => {
    if (!userId && !orgId) return

    setLoading(true)
    setError(null)

    try {
      const data = await fetchDashboardData({ userId, orgId })
      setScans(data.scans)
      setStats(data.stats)
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Failed to load dashboard')
    } finally {
      setLoading(false)
    }
  }, [userId, orgId])

  useEffect(() => {
    load()
  }, [load])

  async function handleDelete(id: string) {
    setDeletingId(id)

    try {
      await deleteScan(id)
      setScans((current) => current.filter((scan) => scan.id !== id))
      setStats((current) => {
        if (!current) return current

        return {
          ...current,
          total_scans: Math.max(0, current.total_scans - 1),
          completed_scans: Math.max(0, current.completed_scans - 1)
        }
      })
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Failed to delete scan')
    } finally {
      setDeletingId(null)
    }
  }

  return {
    scans,
    stats,
    loading,
    error,
    refresh: load,
    deletingId,
    handleDelete
  }
}
EOF

mkdir -p "lib"
cat > "lib/api.ts" <<'EOF'
import { API_BASE_URL } from '@/lib/config'
import type { DashboardStats, ScanSummary } from '@/lib/types'

async function handleJson<T>(response: Response): Promise<T> {
  if (!response.ok) {
    const text = await response.text()
    throw new Error(text || 'Request failed')
  }

  return response.json() as Promise<T>
}

export async function fetchDashboardData(params: { userId?: string; orgId?: string }) {
  const search = new URLSearchParams()

  if (params.orgId) {
    search.set('org_id', params.orgId)
  } else if (params.userId) {
    search.set('user_id', params.userId)
  }

  const query = search.toString()
  const suffix = query ? `?${query}` : ''

  const [scans, stats] = await Promise.all([
    fetch(`${API_BASE_URL}/scans${suffix}`, { cache: 'no-store' }).then(handleJson<ScanSummary[]>),
    fetch(`${API_BASE_URL}/stats${suffix}`, { cache: 'no-store' }).then(handleJson<DashboardStats>)
  ])

  return { scans, stats }
}

export async function deleteScan(id: string) {
  await fetch(`${API_BASE_URL}/scans/${id}`, {
    method: 'DELETE'
  }).then(handleJson<{ message: string }>)
}
EOF

cat > "lib/config.ts" <<'EOF'
export const API_BASE_URL = process.env.NEXT_PUBLIC_API_BASE_URL || 'http://localhost:8000'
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
EOF

cat > "lib/utils.ts" <<'EOF'
import { clsx, type ClassValue } from 'clsx'
import { twMerge } from 'tailwind-merge'

export function cn(...inputs: ClassValue[]) {
  return twMerge(clsx(inputs))
}

export function formatRelative(dateString?: string | null) {
  if (!dateString) return 'Unknown'

  const date = new Date(dateString.endsWith('Z') ? dateString : `${dateString}Z`)
  if (Number.isNaN(date.getTime())) return 'Unknown'

  const diff = Date.now() - date.getTime()
  const minutes = Math.floor(diff / 60000)
  const hours = Math.floor(minutes / 60)
  const days = Math.floor(hours / 24)

  if (minutes < 1) return 'Just now'
  if (minutes < 60) return `${minutes}m ago`
  if (hours < 24) return `${hours}h ago`
  if (days < 7) return `${days}d ago`

  return new Intl.DateTimeFormat('en-GB', {
    day: '2-digit',
    month: 'short',
    year: 'numeric'
  }).format(date)
}

export function getRiskTone(score: number, level?: string | null) {
  if (level === 'critical' || score < 50) {
    return {
      label: 'Blocked',
      dot: 'bg-danger/90',
      badge: 'border-danger/25 bg-danger/10 text-danger',
      ring: 'stroke-danger'
    }
  }

  if (level === 'high' || score < 80) {
    return {
      label: 'Conditional',
      dot: 'bg-warning/90',
      badge: 'border-warning/25 bg-warning/10 text-warning',
      ring: 'stroke-warning'
    }
  }

  return {
    label: 'Approved',
    dot: 'bg-success/90',
    badge: 'border-success/25 bg-success/10 text-success',
    ring: 'stroke-success'
  }
}

export function titleCase(input?: string | null) {
  if (!input) return '—'

  return input
    .replace(/[_-]/g, ' ')
    .split(' ')
    .filter(Boolean)
    .map((word) => word.charAt(0).toUpperCase() + word.slice(1))
    .join(' ')
}

export function clampScore(score?: number | null) {
  return Math.max(0, Math.min(100, Number(score ?? 0)))
}
EOF

cat > "middleware.ts" <<'EOF'
import { clerkMiddleware, createRouteMatcher } from '@clerk/nextjs/server'

const isProtectedRoute = createRouteMatcher([
  '/dashboard(.*)',
  '/report(.*)',
  '/approvals(.*)',
  '/api-keys(.*)',
  '/frameworks(.*)',
  '/submit(.*)',
  '/demo(.*)'
])

export default clerkMiddleware(async (auth, req) => {
  if (isProtectedRoute(req)) {
    await auth.protect()
  }
})

export const config = {
  matcher: ['/((?!_next|.*\\..*).*)', '/']
}
EOF

cat > "next-env.d.ts" <<'EOF'
/// <reference types="next" />
/// <reference types="next/image-types/global" />

// NOTE: This file should not be edited
// see https://nextjs.org/docs/app/api-reference/config/typescript for more information.
EOF

cat > "next.config.mjs" <<'EOF'
/** @type {import('next').NextConfig} */
const nextConfig = {
  experimental: {
    typedRoutes: true
  }
}

export default nextConfig
EOF

cat > "package.json" <<'EOF'
{
  "name": "verun-batch1",
  "version": "0.1.0",
  "private": true,
  "scripts": {
    "dev": "next dev",
    "build": "next build",
    "start": "next start",
    "lint": "next lint"
  },
  "dependencies": {
    "@clerk/nextjs": "^6.15.4",
    "clsx": "^2.1.1",
    "lucide-react": "^0.511.0",
    "next": "15.2.4",
    "react": "19.0.0",
    "react-dom": "19.0.0",
    "tailwind-merge": "^3.3.0"
  },
  "devDependencies": {
    "@types/node": "^22.13.10",
    "@types/react": "^19.0.10",
    "@types/react-dom": "^19.0.4",
    "autoprefixer": "^10.4.20",
    "postcss": "^8.5.3",
    "tailwindcss": "^3.4.17",
    "typescript": "^5.8.2"
  }
}
EOF

cat > "postcss.config.mjs" <<'EOF'
export default {
  plugins: {
    tailwindcss: {},
    autoprefixer: {}
  }
}
EOF

cat > "tailwind.config.ts" <<'EOF'
import type { Config } from 'tailwindcss'

export default {
  content: [
    './app/**/*.{js,ts,jsx,tsx,mdx}',
    './components/**/*.{js,ts,jsx,tsx,mdx}',
    './hooks/**/*.{js,ts,jsx,tsx,mdx}',
    './lib/**/*.{js,ts,jsx,tsx,mdx}'
  ],
  theme: {
    extend: {
      colors: {
        background: '#07090d',
        panel: 'rgba(13, 17, 24, 0.88)',
        panelAlt: '#111723',
        success: '#44d19e',
        warning: '#f5a524',
        danger: '#ff6b81',
        info: '#6ea8ff'
      },
      fontFamily: {
        sans: ['var(--font-sans)'],
        mono: ['var(--font-mono)']
      },
      boxShadow: {
        panel: '0 20px 70px rgba(0, 0, 0, 0.35)',
        'panel-sm': '0 12px 32px rgba(0, 0, 0, 0.28)'
      },
      backdropBlur: {
        xs: '2px'
      }
    }
  },
  plugins: []
} satisfies Config
EOF

cat > "tsconfig.json" <<'EOF'
{
  "compilerOptions": {
    "target": "ES2017",
    "lib": ["dom", "dom.iterable", "esnext"],
    "allowJs": false,
    "skipLibCheck": true,
    "strict": true,
    "noEmit": true,
    "esModuleInterop": true,
    "module": "esnext",
    "moduleResolution": "bundler",
    "resolveJsonModule": true,
    "isolatedModules": true,
    "jsx": "preserve",
    "incremental": true,
    "plugins": [
      {
        "name": "next"
      }
    ],
    "paths": {
      "@/*": ["./*"]
    }
  },
  "include": ["next-env.d.ts", "**/*.ts", "**/*.tsx", ".next/types/**/*.ts"],
  "exclude": ["node_modules"]
}
EOF

echo "Batch 1 files written."

