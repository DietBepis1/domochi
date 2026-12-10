import { Form, Link } from '@inertiajs/react'

import SubmitButton from '@/components/SubmitButton'
import TextField from '@/components/TextField'
import AuthLayout from '@/layouts/AuthLayout'

export default function SignUp() {
  return (
    <AuthLayout title="Create an account">
      <Form
        action="/registration"
        method="post"
        resetOnError={['password', 'password_confirmation']}
        className="space-y-4"
      >
        {({ errors, processing }) => (
          <>
            <TextField
              label="Email address"
              name="email_address"
              type="email"
              autoComplete="username"
              required
              autoFocus
              error={errors.email_address}
            />
            <TextField
              label="Password"
              name="password"
              type="password"
              autoComplete="new-password"
              required
              minLength={8}
              maxLength={72}
              error={errors.password}
            />
            <TextField
              label="Confirm password"
              name="password_confirmation"
              type="password"
              autoComplete="new-password"
              required
              maxLength={72}
              error={errors.password_confirmation}
            />
            <SubmitButton processing={processing}>Sign up</SubmitButton>
          </>
        )}
      </Form>
      <p className="mt-4 text-center text-sm">
        Already have an account?{' '}
        <Link href="/session/new" className="text-indigo-600 hover:underline">
          Sign in
        </Link>
      </p>
    </AuthLayout>
  )
}
