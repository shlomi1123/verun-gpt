'use client'

import Link from 'next/link'
import { UserButton, useOrganization, useUser } from '@clerk/nextjs'
import { Building2, Search } from 'lucide-react'

export function AppHeader() {
  const { organization } = useOrganization()
  const { user } = useUser()

  return (
    <header className="sticky top-0 z-30 border-b border-white/6 bg-background/80 backdrop-blur-xl">
      <div className="flex h-16 items-center justify-between gap-4 px-5 lg:px-8">
        <div className="flex min-w-0 items-center gap-3">
          <div className="hidden items-center gap-2 rounded-xl border border-white/8 bg-white/[0.03] px-3 py-2 text-sm text-white/45 lg:flex">
            <Search className="h-4 w-4" />
            <span>Search scans, agents, approvals…</span>
          </div>
        </div>

        <div className="flex items-center gap-3">
          <Link
            href="/submit"
            className="hidden rounded-xl border border-white/10 bg-white/[0.04] px-3.5 py-2 text-sm text-white/75 transition hover:bg-white/[0.08] hover:text-white sm:inline-flex"
          >
            New scan
          </Link>

          <div className="hidden items-center gap-2 rounded-xl border border-white/8 bg-white/[0.03] px-3 py-2 sm:flex">
            <Building2 className="h-4 w-4 text-white/35" />
            <div className="min-w-0">
              <p className="truncate text-xs uppercase tracking-[0.18em] text-white/30">Workspace</p>
              <p className="truncate text-sm text-white/75">{organization?.name || user?.firstName || 'Personal workspace'}</p>
            </div>
          </div>

          <UserButton
            appearance={{
              elements: {
                avatarBox: 'h-9 w-9 rounded-xl ring-1 ring-white/10'
              }
            }}
          />
        </div>
      </div>
    </header>
  )
}
