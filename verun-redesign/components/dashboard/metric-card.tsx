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
