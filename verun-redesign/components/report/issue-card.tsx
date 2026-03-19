'use client'

import { useState } from 'react'
import { AlertTriangle, ChevronDown, ChevronUp, Info, Wand2, XCircle } from 'lucide-react'

import { Card, CardContent } from '@/components/ui/card'
import { Button } from '@/components/ui/button'
import type { Issue } from '@/lib/types'
import { cn, titleCase } from '@/lib/utils'

const tones: Record<string, { wrapper: string; label: string; icon: typeof AlertTriangle }> = {
  critical: {
    wrapper: 'border-danger/20 bg-danger/10',
    label: 'border-danger/20 bg-danger/10 text-danger',
    icon: XCircle
  },
  high: {
    wrapper: 'border-warning/20 bg-warning/10',
    label: 'border-warning/20 bg-warning/10 text-warning',
    icon: AlertTriangle
  },
  medium: {
    wrapper: 'border-yellow-400/15 bg-yellow-400/5',
    label: 'border-yellow-400/20 bg-yellow-400/10 text-yellow-300',
    icon: AlertTriangle
  },
  low: {
    wrapper: 'border-info/15 bg-info/5',
    label: 'border-info/20 bg-info/10 text-info',
    icon: Info
  }
}

export function IssueCard({
  issue,
  index,
  onFix
}: {
  issue: Issue
  index: number
  onFix: (index: number) => void
}) {
  const [open, setOpen] = useState(false)
  const tone = tones[issue.severity] || tones.low
  const Icon = tone.icon

  return (
    <Card className={cn('transition', tone.wrapper)}>
      <CardContent className="p-0">
        <button type="button" className="w-full px-5 py-4 text-left" onClick={() => setOpen((value) => !value)}>
          <div className="flex flex-col gap-3 xl:flex-row xl:items-center">
            <div className="flex min-w-0 flex-1 items-start gap-3">
              <span className={cn('inline-flex items-center gap-1.5 rounded-full border px-2.5 py-1 text-[11px] uppercase tracking-[0.16em]', tone.label)}>
                <Icon className="h-3.5 w-3.5" />
                {issue.severity}
              </span>
              <div className="min-w-0">
                <p className="text-sm font-medium text-white">{issue.message}</p>
                <p className="mt-1 text-sm text-white/40">{titleCase(issue.category)}</p>
              </div>
            </div>

            <div className="flex items-center gap-2 xl:justify-end">
              {issue.pack ? (
                <span className="rounded-full border border-white/10 bg-white/[0.03] px-2.5 py-1 text-[11px] text-white/50">
                  {titleCase(issue.pack)}
                </span>
              ) : null}
              {open ? <ChevronUp className="h-4 w-4 text-white/35" /> : <ChevronDown className="h-4 w-4 text-white/35" />}
            </div>
          </div>
        </button>

        {open ? (
          <div className="border-t border-white/8 px-5 py-4">
            <p className="text-[11px] uppercase tracking-[0.18em] text-white/35">Suggested fix</p>
            <p className="mt-2 text-sm leading-6 text-white/65">{issue.fix}</p>
            <div className="mt-4">
              <Button size="sm" onClick={() => onFix(index)}>
                <Wand2 className="h-4 w-4" />
                Fix this issue
              </Button>
            </div>
          </div>
        ) : null}
      </CardContent>
    </Card>
  )
}
