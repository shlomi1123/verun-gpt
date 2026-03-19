import { Wand2 } from 'lucide-react'

import { IssueCard } from '@/components/report/issue-card'
import { Button } from '@/components/ui/button'
import { Card, CardContent } from '@/components/ui/card'
import type { Issue } from '@/lib/types'

export function IssuesList({
  issues,
  onFix,
  onFixAll
}: {
  issues: Issue[]
  onFix: (index: number) => void
  onFixAll: () => void
}) {
  if (!issues.length) {
    return (
      <Card>
        <CardContent className="py-14 text-center">
          <div className="mx-auto flex h-10 w-10 items-center justify-center rounded-2xl border border-success/20 bg-success/10 text-success">
            <Wand2 className="h-5 w-5" />
          </div>
          <h3 className="mt-4 text-lg font-semibold text-white">No issues found</h3>
          <p className="mt-2 text-sm text-white/45">This scan did not return any fixable findings.</p>
        </CardContent>
      </Card>
    )
  }

  return (
    <div className="space-y-3">
      <div className="flex justify-end">
        <Button size="sm" onClick={onFixAll}>
          <Wand2 className="h-4 w-4" />
          Fix all issues
        </Button>
      </div>
      {issues.map((issue, index) => (
        <IssueCard key={`${issue.message}-${index}`} issue={issue} index={index} onFix={onFix} />
      ))}
    </div>
  )
}
