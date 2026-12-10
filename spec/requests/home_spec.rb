require "rails_helper"

RSpec.describe "Home", type: :request do
  it "redirects guests to sign in" do
    get root_path
    expect(response).to redirect_to(new_session_path)
  end

  it "renders the home page for a signed-in user" do
    user = create(:user)
    sign_in_as user

    get root_path

    expect(inertia).to render_component("home/index")
    expect(inertia).to have_props(auth: { user: { id: user.id, email_address: user.email_address } })
  end
end
