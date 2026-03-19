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
