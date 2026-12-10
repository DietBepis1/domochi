require "rails_helper"

RSpec.describe "Sessions", type: :request do
  let(:user) { create(:user) }

  describe "GET /session/new" do
    it "renders the sign-in page" do
      get new_session_path
      expect(inertia).to render_component("sessions/new")
      expect(inertia).to have_props(auth: { user: nil })
    end
  end

  describe "POST /session" do
    it "signs in with valid credentials" do
      post session_path, params: { email_address: user.email_address, password: "password123" }
      expect(response).to redirect_to(root_url)
      expect(cookies[:session_id]).to be_present
    end

    it "rejects invalid credentials" do
      post session_path, params: { email_address: user.email_address, password: "wrong" }
      expect(response).to redirect_to(new_session_path)
      expect(flash[:alert]).to be_present
    end
  end

  describe "DELETE /session" do
    it "signs out" do
      sign_in_as user
      delete session_path
      expect(response).to redirect_to(new_session_path)
      expect(user.sessions.count).to eq(0)
    end
  end
end
