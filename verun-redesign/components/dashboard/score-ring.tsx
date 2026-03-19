import { clampScore, getRiskTone } from '@/lib/utils'

export function ScoreRing({ score }: { score: number }) {
  const normalized = clampScore(score)
  const radius = 16
  const circumference = 2 * Math.PI * radius
  const offset = circumference - (normalized / 100) * circumference
  const tone = getRiskTone(normalized)

  return (
    <div className="relative h-10 w-10">
      <svg viewBox="0 0 40 40" className="h-10 w-10 -rotate-90">
        <circle cx="20" cy="20" r={radius} fill="none" stroke="rgba(255,255,255,0.08)" strokeWidth="4" />
        <circle
          cx="20"
          cy="20"
          r={radius}
          fill="none"
          stroke="currentColor"
          strokeWidth="4"
          strokeDasharray={circumference}
          strokeDashoffset={offset}
          strokeLinecap="round"
          className={tone.ring}
        />
      </svg>
      <div className="absolute inset-0 flex items-center justify-center text-[10px] font-medium text-white/80">{normalized}</div>
    </div>
  )
}
