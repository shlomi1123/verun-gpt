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
