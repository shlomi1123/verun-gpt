import { CheckCircle2 } from 'lucide-react'

import { Card, CardContent } from '@/components/ui/card'
import { RemediationCard } from '@/components/report/remediation-card'
import type { RemediationItem } from '@/lib/types'

export function RemediationList({ items }: { items: RemediationItem[] }) {
  if (!items.length) {
    return (
      <Card>
        <CardContent className="py-14 text-center">
          <CheckCircle2 className="mx-auto h-10 w-10 text-success" />
          <h3 className="mt-4 text-lg font-semibold text-white">No remediation backlog</h3>
          <p className="mt-2 text-sm text-white/45">The current scan returned no prioritized fixes.</p>
        </CardContent>
      </Card>
    )
  }

  return (
    <div className="space-y-3">
      {items.map((item, index) => (
        <RemediationCard key={`${item.title}-${index}`} item={item} defaultOpen={index === 0} />
      ))}
    </div>
  )
}
