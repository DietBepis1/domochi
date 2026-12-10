import { Head, Link, usePage } from '@inertiajs/react'
import type { ReactNode } from 'react'

import FlashMessages from '@/components/FlashMessages'

export default function AppLayout({ title, children }: { title: string; children: ReactNode }) {
  const { auth } = usePage().props

  return (
    <div className="min-h-screen bg-gray-50">
      <Head title={title} />
      <header className="border-b bg-white">
        <nav className="mx-auto flex max-w-5xl items-center justify-between px-4 py-3">
          <Link href="/" className="text-lg font-semibold text-gray-900">
            Domochi
          </Link>
          {auth.user && (
            <div className="flex items-center gap-4 text-sm text-gray-600">
              <span>{auth.user.email_address}</span>
              <Link href="/session" method="delete" as="button" className="hover:text-gray-900">
                Sign out
              </Link>
            </div>
          )}
        </nav>
      </header>
      <main className="mx-auto max-w-5xl px-4 py-8">
        <FlashMessages />
        {children}
      </main>
    </div>
  )
}
