'use client'

import { CircleHelp } from 'lucide-react'

export function InfoHint({ content }: { content: string }) {
  return (
    <span className="group relative inline-flex align-middle">
      <span className="inline-flex h-4 w-4 cursor-help items-center justify-center rounded-full text-white/30 transition hover:text-white/70">
        <CircleHelp className="h-4 w-4" />
      </span>
      <span className="pointer-events-none absolute left-1/2 top-full z-40 mt-2 hidden w-72 -translate-x-1/2 rounded-2xl border border-white/10 bg-background px-3 py-2 text-xs leading-5 text-white/70 shadow-panel group-hover:block">
        {content}
      </span>
    </span>
  )
}
