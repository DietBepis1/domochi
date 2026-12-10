import { render, screen } from '@testing-library/react'
import { describe, expect, it } from 'vitest'

import TextField from './TextField'

describe('TextField', () => {
  it('associates the label with the input', () => {
    render(<TextField label="Email address" name="email_address" type="email" />)
    expect(screen.getByLabelText('Email address')).toHaveAttribute('name', 'email_address')
  })

  it('shows the first error message and marks the input invalid', () => {
    render(<TextField label="Password" name="password" error={['is too short', 'is weak']} />)
    expect(screen.getByText('is too short')).toBeInTheDocument()
    expect(screen.queryByText('is weak')).not.toBeInTheDocument()
    expect(screen.getByLabelText('Password')).toHaveAttribute('aria-invalid', 'true')
  })
})
