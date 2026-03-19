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
