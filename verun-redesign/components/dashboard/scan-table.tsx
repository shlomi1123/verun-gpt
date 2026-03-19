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
