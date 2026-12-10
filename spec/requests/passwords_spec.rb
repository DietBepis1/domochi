require "rails_helper"

RSpec.describe "Passwords", type: :request do
  include ActiveJob::TestHelper

  let(:user) { create(:user) }

  it "renders the forgot-password page" do
    get new_password_path
    expect(inertia).to render_component("passwords/new")
  end

  it "emails reset instructions" do
    expect {
      post passwords_path, params: { email_address: user.email_address }
    }.to have_enqueued_mail(PasswordsMailer, :reset)
    expect(response).to redirect_to(new_session_path)
  end

  it "resets the password with a valid token" do
    token = user.password_reset_token
    get edit_password_path(token)
    expect(inertia).to render_component("passwords/edit")
    expect(inertia).to have_props(token: token)

    put password_path(token), params: { password: "newpassword1", password_confirmation: "newpassword1" }
    expect(response).to redirect_to(new_session_path)
    expect(user.reload.authenticate("newpassword1")).to be_truthy
  end

  it "rejects an invalid token" do
    get edit_password_path("bogus")
    expect(response).to redirect_to(new_password_path)
  end
end
