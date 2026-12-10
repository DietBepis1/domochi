import { Head } from '@inertiajs/react'
import type { ReactNode } from 'react'

import FlashMessages from '@/components/FlashMessages'

export default function AuthLayout({ title, children }: { title: string; children: ReactNode }) {
  return (
    <main className="flex min-h-screen items-center justify-center bg-gray-50 px-4">
      <Head title={title} />
      <div className="w-full max-w-sm">
        <h1 className="mb-6 text-center text-2xl font-semibold text-gray-900">{title}</h1>
        <FlashMessages />
        <div className="rounded-lg bg-white p-6 shadow">{children}</div>
      </div>
    </main>
  )
}
