# frozen_string_literal: true

# Base controller for pages rendered with Inertia (React components in app/frontend/pages).
# Flash :notice and :alert are passed to the frontend automatically (page.flash).
class InertiaController < ApplicationController
  # Share data with all Inertia responses: https://inertia-rails.dev/guide/shared-data
  inertia_share auth: -> {
    { user: authenticated? ? Current.user.as_json(only: %i[id email_address]) : nil }
  }
end
