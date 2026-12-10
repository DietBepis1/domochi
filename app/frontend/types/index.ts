export type FlashData = {
  notice?: string
  alert?: string
}

export type User = {
  id: number
  email_address: string
}

// Props shared with every page by InertiaController (inertia_share)
export type SharedProps = {
  auth: {
    user: User | null
  }
}
