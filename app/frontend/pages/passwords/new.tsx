import { Form, Link } from '@inertiajs/react'

import SubmitButton from '@/components/SubmitButton'
import TextField from '@/components/TextField'
import AuthLayout from '@/layouts/AuthLayout'

export default function ForgotPassword() {
  return (
    <AuthLayout title="Forgot your password?">
      <Form action="/passwords" method="post" className="space-y-4">
        {({ processing }) => (
          <>
            <TextField
              label="Email address"
              name="email_address"
              type="email"
              autoComplete="username"
              required
              autoFocus
            />
            <SubmitButton processing={processing}>Email reset instructions</SubmitButton>
          </>
        )}
      </Form>
      <p className="mt-4 text-center text-sm">
        <Link href="/session/new" className="text-indigo-600 hover:underline">
          Back to sign in
        </Link>
      </p>
    </AuthLayout>
  )
}
