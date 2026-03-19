import { Fragment } from 'react'

function cleanInline(text: string) {
  return text.replace(/\*\*/g, '').replace(/__/g, '').trim()
}

export function MarkdownContent({ content }: { content?: string | null }) {
  if (!content) {
    return <p className="text-sm text-white/45">No AI summary returned for this scan.</p>
  }

  const lines = content.split('\n')

  return (
    <div className="space-y-3">
      {lines.map((rawLine, index) => {
        const line = rawLine.trim()

        if (!line) return <div key={index} className="h-2" />

        if (line.startsWith('### ') || line.startsWith('## ') || line.startsWith('# ')) {
          return (
            <h3 key={index} className="pt-2 text-lg font-semibold text-white first:pt-0">
              {cleanInline(line.replace(/^#+\s*/, ''))}
            </h3>
          )
        }

        if (line.startsWith('- ') || line.startsWith('* ')) {
          return (
            <div key={index} className="flex items-start gap-3 text-sm leading-6 text-white/60">
              <span className="mt-2 h-1.5 w-1.5 rounded-full bg-white/35" />
              <span>{cleanInline(line.slice(2))}</span>
            </div>
          )
        }

        return (
          <Fragment key={index}>
            <p className="text-sm leading-7 text-white/60">{cleanInline(line)}</p>
          </Fragment>
        )
      })}
    </div>
  )
}
