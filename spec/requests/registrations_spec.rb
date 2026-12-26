require "rails_helper"

RSpec.describe "Registrations", type: :request do
  define_negated_matcher :not_change, :change

  let(:user_params) do
    {
      email_address: "new@example.com",
      first_name: "Bandit",
      last_name: "Piludu",
      password: "password123",
      password_confirmation: "password123"
    }
  end

  let(:organization_params) do
    {
      name: "Acme Rentals",
      address_line_1: "100 Market Street",
      city: "Springfield",
      region: "IL",
      country: "us",
      postal_code: "62701"
    }
  end

  let(:admin_params) { user_params.merge(role_kind: "admin", organization: organization_params) }

  describe "GET /registration/new" do
    it "renders the sign-up page" do
      get new_registration_path
      expect(inertia).to render_component("registrations/new")
    end
  end

  describe "POST /registration" do
    context "as a tenant" do
      it "creates a tenant with no organization and signs them in" do
        expect { post registration_path, params: user_params }.to change(User, :count).by(1)

        expect(User.last).to have_attributes(role: "tenant", organization: nil)
        expect(response).to redirect_to(root_path)
        expect(cookies[:session_id]).to be_present
      end

      it "ignores an organization unless signing up as an admin" do
        expect {
          post registration_path, params: user_params.merge(role_kind: "tenant", organization: organization_params)
        }.not_to change(Organization, :count)

        expect(User.last).to have_attributes(role: "tenant", organization: nil)
      end

      it "doesn't let the request choose the role directly" do
        post registration_path, params: user_params.merge(role: "admin")

        expect(User.last).to be_tenant
      end

      it "returns validation errors" do
        post registration_path, params: user_params.merge(password_confirmation: "mismatch")
        expect(response).to redirect_to(new_registration_path)

        follow_redirect!
        expect(inertia).to have_props(errors: { password_confirmation: [ "doesn't match Password" ] })
      end

      it "returns an error when the first name is missing" do
        expect {
          post registration_path, params: user_params.except(:first_name)
        }.not_to change(User, :count)

        expect(response).to redirect_to(new_registration_path)
        follow_redirect!
        expect(inertia.props[:errors]).to include(first_name: [ "can't be blank" ])
      end
    end

    context "as an organization admin" do
      it "creates the organization and an admin user in it" do
        expect { post registration_path, params: admin_params }
          .to change(User, :count).by(1)
          .and change(Organization, :count).by(1)

        user = User.last
        expect(user).to be_admin
        expect(user.organization).to have_attributes(name: "Acme Rentals", city: "Springfield", country: "US")
        expect(response).to redirect_to(root_path)
        expect(cookies[:session_id]).to be_present
      end

      it "creates neither record when the organization is invalid" do
        params = admin_params.deep_merge(organization: { city: "" })

        expect { post registration_path, params: }
          .to not_change(User, :count)
          .and not_change(Organization, :count)

        expect(response).to redirect_to(new_registration_path)
        follow_redirect!
        expect(inertia.props[:errors]).to include("organization.city": [ "can't be blank" ])
      end

      it "creates neither record when the user is invalid" do
        create(:user, email_address: user_params[:email_address])

        expect { post registration_path, params: admin_params }
          .to not_change(User, :count)
          .and not_change(Organization, :count)

        follow_redirect!
        expect(inertia.props[:errors]).to include(email_address: [ "has already been taken" ])
      end

      it "signs up a tenant when role_kind is admin but no organization name is sent" do
        params = admin_params.merge(organization: organization_params.except(:name))

        expect { post registration_path, params: }.not_to change(Organization, :count)
        expect(User.last).to have_attributes(role: "tenant", organization: nil)
      end
    end
  end
end
