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
