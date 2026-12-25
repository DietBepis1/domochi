require "rails_helper"

RSpec.describe "Registrations", type: :request do
  describe "GET /registration/new" do
    it "renders the sign-up page" do
      get new_registration_path
      expect(inertia).to render_component("registrations/new")
    end
  end

  describe "POST /registration" do
    let(:params) do
     { 
      email_address: "new@example.com",
      first_name: 'Bandit',
      last_name: 'Piludu',
      phone_number: nil,
      role: 'tenant',
      password: "password123",
      password_confirmation: "password123"
    } 
    end

    it "creates a user and signs them in" do
      expect { post registration_path, params: params }.to change(User, :count).by(1)
      expect(response).to redirect_to(root_path)
      expect(cookies[:session_id]).to be_present
    end

    it "returns validation errors" do
      post registration_path, params: params.merge(password_confirmation: "mismatch")
      expect(response).to redirect_to(new_registration_path)

      follow_redirect!
      expect(inertia).to have_props(errors: { password_confirmation: [ "doesn't match Password" ] })
    end
  end
end
