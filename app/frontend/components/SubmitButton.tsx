import type { ReactNode } from 'react'

export default function SubmitButton({ processing, children }: { processing: boolean; children: ReactNode }) {
  return (
    <button
      type="submit"
      disabled={processing}
      className="w-full rounded-md bg-indigo-600 px-4 py-2 font-medium text-white shadow-sm hover:bg-indigo-500 disabled:opacity-50"
    >
      {children}
    </button>
  )
}
