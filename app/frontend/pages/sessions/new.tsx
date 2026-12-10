import { Form, Link } from '@inertiajs/react'

import SubmitButton from '@/components/SubmitButton'
import TextField from '@/components/TextField'
import AuthLayout from '@/layouts/AuthLayout'

export default function SignIn() {
  return (
    <AuthLayout title="Sign in">
      <Form action="/session" method="post" resetOnError={['password']} className="space-y-4">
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
            <TextField
              label="Password"
              name="password"
              type="password"
              autoComplete="current-password"
              required
              maxLength={72}
            />
            <SubmitButton processing={processing}>Sign in</SubmitButton>
          </>
        )}
      </Form>
      <div className="mt-4 flex justify-between text-sm">
        <Link href="/passwords/new" className="text-indigo-600 hover:underline">
          Forgot password?
        </Link>
        <Link href="/registration/new" className="text-indigo-600 hover:underline">
          Create an account
        </Link>
      </div>
    </AuthLayout>
  )
}
