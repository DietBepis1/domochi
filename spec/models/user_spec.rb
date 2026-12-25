require "rails_helper"

RSpec.describe User, type: :model do
  subject { build(:user) }

  it { is_expected.to have_many(:sessions).dependent(:destroy) }
  it { is_expected.to validate_presence_of(:email_address) }
  it { is_expected.to validate_uniqueness_of(:email_address).ignoring_case_sensitivity }
  it { is_expected.to validate_length_of(:password).is_at_least(8) }
  it { is_expected.to validate_presence_of(:first_name) }

  describe "with a new organization" do
    it "saves both together" do
      user = build(:user, organization: build(:organization))

      expect { user.save! }.to change(Organization, :count).by(1)
      expect(user.reload.organization).to be_persisted
    end

    it "saves neither when the organization is invalid" do
      user = build(:user, organization: build(:organization, city: ""))

      expect(user.save).to be(false)
      expect(user.errors[:"organization.city"]).to include("can't be blank")
      expect(Organization.count).to eq(0)
    end
  end

  it "normalizes the email address" do
    user = build(:user, email_address: "  Someone@Example.COM ")
    expect(user.email_address).to eq("someone@example.com")
  end

  it "rejects malformed email addresses" do
    expect(build(:user, email_address: "not-an-email")).not_to be_valid
  end
end
