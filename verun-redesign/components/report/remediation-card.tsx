'use client'

import { useState } from 'react'
import { ChevronDown, ChevronUp, Sparkles, Timer, Wrench, Zap } from 'lucide-react'

import { Card, CardContent } from '@/components/ui/card'
import type { RemediationItem } from '@/lib/types'
import { cn, getEffortLabel, titleCase } from '@/lib/utils'

const severityTone: Record<string, string> = {
  critical: 'text-danger',
  high: 'text-warning',
  medium: 'text-yellow-300',
  low: 'text-info'
}

const effortIcons: Record<string, typeof Zap> = {
  quick: Zap,
  moderate: Wrench,
  significant: Timer
}

export function RemediationCard({ item, defaultOpen = false }: { item: RemediationItem; defaultOpen?: boolean }) {
  const [open, setOpen] = useState(defaultOpen)
  const Icon = effortIcons[item.effort] || Wrench

  return (
    <Card className={cn(open ? 'border-white/12 bg-panelAlt/80' : 'bg-panel/90')}>
      <button type="button" onClick={() => setOpen((value) => !value)} className="w-full text-left">
        <CardContent className="p-5">
          <div className="flex flex-col gap-4 xl:flex-row xl:items-center">
            <div className="flex min-w-0 flex-1 items-start gap-4">
              <div className="flex h-10 w-10 flex-shrink-0 items-center justify-center rounded-2xl border border-white/10 bg-white/[0.03] text-sm font-semibold text-white/70">
                {item.priority}
              </div>
              <div className="min-w-0">
                <div className="flex flex-wrap items-center gap-2">
                  <h3 className="text-sm font-medium text-white">{item.title}</h3>
                  <span className={cn('text-xs uppercase tracking-[0.18em]', severityTone[item.severity] || 'text-white/45')}>
                    {titleCase(item.severity)}
                  </span>
                </div>
                <p className="mt-2 text-sm leading-6 text-white/50">{item.what}</p>
              </div>
            </div>

            <div className="flex flex-wrap items-center gap-3 xl:justify-end">
              <span className="inline-flex items-center gap-1.5 rounded-full border border-white/10 bg-white/[0.03] px-2.5 py-1 text-xs text-white/65">
                <Icon className="h-3.5 w-3.5" />
                {getEffortLabel(item.effort)}
              </span>
              <span className="inline-flex items-center gap-1.5 rounded-full border border-success/20 bg-success/10 px-2.5 py-1 text-xs text-success">
                <Sparkles className="h-3.5 w-3.5" />
                +{item.score_impact} pts
              </span>
              {open ? <ChevronUp className="h-4 w-4 text-white/35" /> : <ChevronDown className="h-4 w-4 text-white/35" />}
            </div>
          </div>

          {open ? (
            <div className="mt-5 grid gap-4 border-t border-white/8 pt-5 md:grid-cols-2">
              <div>
                <p className="text-[11px] uppercase tracking-[0.2em] text-white/35">What to do</p>
                <p className="mt-2 text-sm leading-6 text-white/60">{item.what}</p>
              </div>
              <div>
                <p className="text-[11px] uppercase tracking-[0.2em] text-white/35">How to implement</p>
                <p className="mt-2 text-sm leading-6 text-white/60">{item.how}</p>
              </div>
            </div>
          ) : null}
        </CardContent>
      </button>
    </Card>
  )
}
