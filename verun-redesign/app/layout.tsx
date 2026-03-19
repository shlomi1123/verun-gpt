import type { Metadata } from 'next'
import { ClerkProvider } from '@clerk/nextjs'
import { Inter, IBM_Plex_Mono } from 'next/font/google'

import './globals.css'

const inter = Inter({
  subsets: ['latin'],
  variable: '--font-sans'
})

const plexMono = IBM_Plex_Mono({
  subsets: ['latin'],
  weight: ['400', '500'],
  variable: '--font-mono'
})

export const metadata: Metadata = {
  title: 'Verun',
  description: 'Compliance and deployment readiness for AI agents'
}

export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <ClerkProvider>
      <html lang="en" suppressHydrationWarning>
        <body className={`${inter.variable} ${plexMono.variable} font-sans text-white`}>{children}</body>
      </html>
    </ClerkProvider>
  )
}
