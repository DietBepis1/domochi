import { Form } from '@inertiajs/react'

import SubmitButton from '@/components/SubmitButton'
import TextField from '@/components/TextField'
import AuthLayout from '@/layouts/AuthLayout'

export default function ResetPassword({ token }: { token: string }) {
  return (
    <AuthLayout title="Choose a new password">
      <Form action={`/passwords/${token}`} method="put" resetOnError className="space-y-4">
        {({ errors, processing }) => (
          <>
            <TextField
              label="New password"
              name="password"
              type="password"
              autoComplete="new-password"
              required
              minLength={8}
              maxLength={72}
              autoFocus
              error={errors.password}
            />
            <TextField
              label="Confirm new password"
              name="password_confirmation"
              type="password"
              autoComplete="new-password"
              required
              maxLength={72}
              error={errors.password_confirmation}
            />
            <SubmitButton processing={processing}>Save</SubmitButton>
          </>
        )}
      </Form>
    </AuthLayout>
  )
}
