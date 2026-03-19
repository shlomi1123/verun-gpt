'use client'

import { useMemo, useState } from 'react'
import { Copy, Loader2, Wand2, X } from 'lucide-react'

import { fixScanIssues } from '@/lib/api'
import type { FixResponse, Issue } from '@/lib/types'
import { Button } from '@/components/ui/button'
import { Card, CardContent, CardHeader } from '@/components/ui/card'

function DiffLine({ line }: { line: NonNullable<FixResponse['diff']>[number] }) {
  if (line.type === 'added') {
    return (
      <div className="flex gap-3 bg-success/10 px-3 py-1.5 text-xs">
        <span className="w-8 flex-shrink-0 text-right text-success">+</span>
        <span className="min-w-0 text-success">{line.content}</span>
      </div>
    )
  }

  if (line.type === 'removed') {
    return (
      <div className="flex gap-3 bg-danger/10 px-3 py-1.5 text-xs">
        <span className="w-8 flex-shrink-0 text-right text-danger">-</span>
        <span className="min-w-0 text-danger">{line.content}</span>
      </div>
    )
  }

  return (
    <div className="flex gap-3 px-3 py-1.5 text-xs text-white/35">
      <span className="w-8 flex-shrink-0 text-right">{line.line}</span>
      <span className="min-w-0">{line.content}</span>
    </div>
  )
}

export function CodeFixerModal({
  scanId,
  issue,
  issueIndex,
  issues,
  fixAll,
  onClose
}: {
  scanId: string
  issue?: Issue
  issueIndex?: number
  issues: Issue[]
  fixAll: boolean
  onClose: () => void
}) {
  const [code, setCode] = useState('')
  const [language, setLanguage] = useState('python')
  const [loading, setLoading] = useState(false)
  const [result, setResult] = useState<FixResponse | null>(null)
  const [showOnlyChanges, setShowOnlyChanges] = useState(true)

  const title = fixAll ? 'Fix all findings' : `Fix issue ${typeof issueIndex === 'number' ? issueIndex + 1 : ''}`
  const description = fixAll
    ? `Paste the relevant code below and Verun will attempt a best-effort fix for ${issues.length} findings.`
    : issue?.message || 'Paste the relevant code block to generate a targeted fix.'

  const diff = useMemo(() => {
    const lines = result?.diff || []
    if (!showOnlyChanges) return lines
    return lines.filter((line) => line.type !== 'unchanged')
  }, [result?.diff, showOnlyChanges])

  async function runFix() {
    if (!code.trim()) return
    setLoading(true)

    try {
      const response = await fixScanIssues({
        scanId,
        code,
        language,
        ...(fixAll ? {} : typeof issueIndex === 'number' ? { issueIndex } : {})
      })
      setResult(response)
    } finally {
      setLoading(false)
    }
  }

  return (
    <div className="fixed inset-0 z-50 bg-black/70 backdrop-blur-sm">
      <div className="mx-auto flex min-h-screen max-w-6xl items-center justify-center p-4">
        <Card className="max-h-[90vh] w-full overflow-hidden">
          <CardHeader className="border-b border-white/8">
            <div>
              <p className="text-[11px] uppercase tracking-[0.2em] text-white/35">Code fixer</p>
              <h3 className="mt-2 text-xl font-semibold text-white">{title}</h3>
              <p className="mt-2 max-w-3xl text-sm text-white/50">{description}</p>
            </div>
            <Button size="sm" variant="ghost" className="h-9 w-9 rounded-lg p-0" onClick={onClose}>
              <X className="h-4 w-4" />
            </Button>
          </CardHeader>
          <CardContent className="grid max-h-[calc(90vh-88px)] gap-0 overflow-hidden p-0 xl:grid-cols-[1fr_1fr]">
            <div className="border-b border-white/8 p-5 xl:border-b-0 xl:border-r">
              <div className="mb-4 flex flex-wrap items-center gap-3">
                <select
                  value={language}
                  onChange={(event) => setLanguage(event.target.value)}
                  className="h-10 rounded-xl border border-white/10 bg-panelAlt px-3 text-sm text-white outline-none"
                >
                  <option value="python">Python</option>
                  <option value="typescript">TypeScript</option>
                  <option value="javascript">JavaScript</option>
                  <option value="go">Go</option>
                </select>
                <Button onClick={runFix} disabled={loading || !code.trim()}>
                  {loading ? <Loader2 className="h-4 w-4 animate-spin" /> : <Wand2 className="h-4 w-4" />}
                  Generate fix
                </Button>
              </div>
              <textarea
                value={code}
                onChange={(event) => setCode(event.target.value)}
                placeholder="Paste the relevant code here"
                className="h-[28rem] w-full rounded-2xl border border-white/10 bg-panelAlt px-4 py-4 font-mono text-sm text-white outline-none"
              />
            </div>

            <div className="flex min-h-0 flex-col p-5">
              <div className="mb-4 flex flex-wrap items-center justify-between gap-3">
                <div>
                  <p className="text-sm font-medium text-white">Generated result</p>
                  <p className="mt-1 text-sm text-white/45">Review the diff before applying it to your codebase.</p>
                </div>
                {result?.fixed_code ? (
                  <div className="flex items-center gap-2">
                    <label className="inline-flex items-center gap-2 text-xs text-white/45">
                      <input
                        type="checkbox"
                        checked={showOnlyChanges}
                        onChange={(event) => setShowOnlyChanges(event.target.checked)}
                        className="rounded border-white/15 bg-panelAlt"
                      />
                      Show only changes
                    </label>
                    <Button size="sm" variant="secondary" onClick={() => navigator.clipboard.writeText(result.fixed_code || '')}>
                      <Copy className="h-4 w-4" />
                      Copy code
                    </Button>
                  </div>
                ) : null}
              </div>

              {!result ? (
                <div className="flex flex-1 items-center justify-center rounded-2xl border border-dashed border-white/10 bg-panelAlt/60 text-sm text-white/40">
                  Run the fixer to generate a patch and summary.
                </div>
              ) : (
                <div className="flex min-h-0 flex-1 flex-col gap-4 overflow-hidden">
                  {result.change_summary ? (
                    <div className="rounded-2xl border border-white/8 bg-panelAlt/75 px-4 py-4 text-sm text-white/60">
                      {result.change_summary}
                    </div>
                  ) : null}

                  <div className="min-h-0 flex-1 overflow-auto rounded-2xl border border-white/8 bg-background/70">
                    {diff.length ? diff.map((line, index) => <DiffLine key={`${line.line}-${line.type}-${index}`} line={line} />) : (
                      <div className="p-6 text-sm text-white/45">No diff returned by the current backend.</div>
                    )}
                  </div>
                </div>
              )}
            </div>
          </CardContent>
        </Card>
      </div>
    </div>
  )
}
