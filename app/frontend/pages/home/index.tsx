import { usePage } from '@inertiajs/react'

import AppLayout from '@/layouts/AppLayout'

export default function Home() {
  const { auth } = usePage().props

  return (
    <AppLayout title="Home">
      <h1 className="text-2xl font-semibold text-gray-900">Welcome, {auth.user?.email_address}</h1>
      <p className="mt-2 text-gray-600">
        Edit <code className="rounded bg-gray-100 px-1">app/frontend/pages/home/index.tsx</code> to get started.
      </p>
    </AppLayout>
  )
}
