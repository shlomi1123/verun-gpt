import { auth } from '@clerk/nextjs/server'
import { redirect } from 'next/navigation'

import { MarketingHomePage } from '@/components/marketing/marketing-home-page'

export default async function HomePage() {
  const { userId } = await auth()

  if (userId) {
    redirect('/dashboard')
  }

  return <MarketingHomePage />
}
