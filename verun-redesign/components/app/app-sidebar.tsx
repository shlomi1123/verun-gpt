'use client'

import Link from 'next/link'
import { usePathname } from 'next/navigation'
import { BarChart3, BadgeCheck, Boxes, Bot, KeyRound, LayoutDashboard, Send, Sparkles } from 'lucide-react'

import { cn } from '@/lib/utils'

const items = [
  {
    href: '/dashboard',
    label: 'Dashboard',
    icon: LayoutDashboard
  },
  {
    href: '/submit',
    label: 'Submit',
    icon: Send
  },
  {
    href: '/approvals',
    label: 'Approvals',
    icon: BadgeCheck
  },
  {
    href: '/api-keys',
    label: 'API Keys',
    icon: KeyRound
  },
  {
    href: '/frameworks',
    label: 'Frameworks',
    icon: Boxes
  },
  {
    href: '/demo',
    label: 'Demo',
    icon: Sparkles
  }
]

export function AppSidebar() {
  const pathname = usePathname()

  return (
    <aside className="hidden w-[272px] shrink-0 border-r border-white/6 bg-panel/70 lg:block">
      <div className="flex h-full flex-col px-4 py-5">
        <div className="flex items-center gap-3 px-3 pb-6">
          <div className="flex h-11 w-11 items-center justify-center rounded-2xl border border-white/10 bg-white/[0.04] shadow-panel-sm">
            <Bot className="h-5 w-5 text-white" />
          </div>
          <div>
            <p className="text-[11px] uppercase tracking-[0.22em] text-white/35">Verun</p>
            <p className="mt-1 text-sm text-white/80">Agent Compliance OS</p>
          </div>
        </div>

        <nav className="space-y-1.5">
          {items.map((item) => {
            const active = pathname === item.href || pathname.startsWith(`${item.href}/`)
            const Icon = item.icon

            return (
              <Link
                key={item.href}
                href={item.href}
                className={cn(
                  'group flex items-center gap-3 rounded-2xl px-3.5 py-3 text-sm transition-colors',
                  active
                    ? 'bg-white/[0.06] text-white shadow-panel-sm'
                    : 'text-white/45 hover:bg-white/[0.03] hover:text-white/80'
                )}
              >
                <Icon className={cn('h-4 w-4', active ? 'text-white' : 'text-white/35 group-hover:text-white/70')} />
                <span>{item.label}</span>
              </Link>
            )
          })}
        </nav>

        <div className="mt-auto rounded-3xl border border-white/8 bg-white/[0.03] p-4">
          <div className="flex items-center gap-3">
            <div className="flex h-10 w-10 items-center justify-center rounded-2xl border border-white/10 bg-background/70">
              <BarChart3 className="h-4 w-4 text-white/65" />
            </div>
            <div>
              <p className="text-xs uppercase tracking-[0.18em] text-white/30">Batch 1</p>
              <p className="mt-1 text-sm text-white/75">Shell + dashboard</p>
            </div>
          </div>
          <p className="mt-4 text-sm leading-6 text-white/45">
            The app shell and dashboard are rebuilt first, with the remaining product surfaces scaffolded for the next batches.
          </p>
        </div>
      </div>
    </aside>
  )
}
