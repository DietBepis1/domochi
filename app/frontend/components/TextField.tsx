import type { InputHTMLAttributes } from 'react'

type Props = InputHTMLAttributes<HTMLInputElement> & {
  label: string
  name: string
  error?: string | string[]
}

export default function TextField({ label, name, error, ...inputProps }: Props) {
  const message = Array.isArray(error) ? error[0] : error
  const id = inputProps.id ?? name

  return (
    <div>
      <label htmlFor={id} className="block text-sm font-medium text-gray-700">
        {label}
      </label>
      <input
        id={id}
        name={name}
        aria-invalid={message ? true : undefined}
        className="mt-1 block w-full rounded-md border-gray-300 shadow-sm focus:border-indigo-500 focus:ring-indigo-500 aria-invalid:border-red-500"
        {...inputProps}
      />
      {message && <p className="mt-1 text-sm text-red-600">{message}</p>}
    </div>
  )
}
