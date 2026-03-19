import type { ReactNode } from 'react'
import { auth } from '@clerk/nextjs/server'
import { redirect } from 'next/navigation'

import { AppShell } from '@/components/app/app-shell'

export default async function ProtectedLayout({ children }: { children: ReactNode }) {
  const { userId } = await auth()

  if (!userId) {
    redirect('/sign-in')
  }

  return <AppShell>{children}</AppShell>
}
