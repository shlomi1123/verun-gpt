import { Card, CardContent, CardHeader } from '@/components/ui/card'
import { safeJson } from '@/lib/utils'

export function ManifestPanel({ manifest }: { manifest?: Record<string, unknown> | null }) {
  return (
    <Card>
      <CardHeader className="border-b border-white/8">
        <div>
          <p className="text-[11px] uppercase tracking-[0.2em] text-white/35">Submitted payload</p>
          <h3 className="mt-2 text-lg font-semibold text-white">Manifest</h3>
        </div>
      </CardHeader>
      <CardContent className="p-0">
        <pre className="max-h-[36rem] overflow-auto px-5 py-5 text-xs leading-6 text-white/55">{safeJson(manifest || {})}</pre>
      </CardContent>
    </Card>
  )
}
