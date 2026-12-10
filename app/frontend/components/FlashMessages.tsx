import { usePage } from '@inertiajs/react'

export default function FlashMessages() {
  const { flash } = usePage()

  return (
    <>
      {flash.notice && (
        <p role="status" className="mb-4 rounded-md bg-green-50 px-4 py-3 text-sm text-green-800">
          {flash.notice}
        </p>
      )}
      {flash.alert && (
        <p role="alert" className="mb-4 rounded-md bg-red-50 px-4 py-3 text-sm text-red-800">
          {flash.alert}
        </p>
      )}
    </>
  )
}
