import { StatusBadge } from '@/components/ui/status-badge'
import { Card, CardContent } from '@/components/ui/card'
import { clampScore, getRiskTone, titleCase } from '@/lib/utils'

export function ReportScorePanel({ score, level }: { score: number; level?: string | null }) {
  const normalizedScore = clampScore(score)
  const tone = getRiskTone(normalizedScore, level)
  const radius = 46
  const circumference = 2 * Math.PI * radius
  const progress = (normalizedScore / 100) * circumference

  return (
    <Card>
      <CardContent className="flex h-full flex-col items-center justify-center gap-5 p-6 text-center">
        <div className="relative flex h-36 w-36 items-center justify-center">
          <svg className="h-36 w-36 -rotate-90" viewBox="0 0 120 120" aria-hidden="true">
            <circle cx="60" cy="60" r={radius} fill="none" stroke="rgba(255,255,255,0.08)" strokeWidth="8" />
            <circle
              cx="60"
              cy="60"
              r={radius}
              fill="none"
              stroke="currentColor"
              strokeWidth="8"
              strokeDasharray={`${progress} ${circumference}`}
              strokeLinecap="round"
              className={tone.ring}
            />
          </svg>
          <div className="absolute">
            <div className="text-4xl font-semibold tracking-tight text-white">{normalizedScore}</div>
            <div className="mt-1 text-xs uppercase tracking-[0.24em] text-white/35">Safety score</div>
          </div>
        </div>

        <StatusBadge score={normalizedScore} level={level} />

        <div className="space-y-1">
          <p className="text-xs uppercase tracking-[0.2em] text-white/35">Risk tier</p>
          <p className="text-sm font-medium text-white">{titleCase(level || tone.label)}</p>
        </div>
      </CardContent>
    </Card>
  )
}
