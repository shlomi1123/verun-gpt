import { cn } from '@/lib/utils'

export interface ReportTabItem {
  id: 'remediation' | 'sandbox' | 'report' | 'issues' | 'manifest'
  label: string
  count?: number | null
}

export function ReportTabs({
  items,
  activeTab,
  onChange
}: {
  items: ReportTabItem[]
  activeTab: ReportTabItem['id']
  onChange: (id: ReportTabItem['id']) => void
}) {
  return (
    <div className="rounded-2xl border border-white/8 bg-panel/70 p-1.5">
      <div className="grid gap-1 sm:grid-cols-2 xl:grid-cols-5">
        {items.map((item) => (
          <button
            key={item.id}
            type="button"
            onClick={() => onChange(item.id)}
            className={cn(
              'flex items-center justify-center gap-2 rounded-xl px-4 py-3 text-sm font-medium transition',
              activeTab === item.id
                ? 'bg-white/8 text-white shadow-panel-sm'
                : 'text-white/45 hover:bg-white/[0.03] hover:text-white/80'
            )}
          >
            <span>{item.label}</span>
            {typeof item.count === 'number' && item.count > 0 ? (
              <span
                className={cn(
                  'rounded-full px-2 py-0.5 text-[11px] tracking-wide',
                  activeTab === item.id ? 'bg-white/10 text-white' : 'bg-white/[0.05] text-white/45'
                )}
              >
                {item.count}
              </span>
            ) : null}
          </button>
        ))}
      </div>
    </div>
  )
}
