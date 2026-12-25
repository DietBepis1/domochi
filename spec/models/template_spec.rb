require "rails_helper"

RSpec.describe Template, type: :model do
  subject { build(:template) }

  it { is_expected.to belong_to(:organization) }
  it { is_expected.to validate_presence_of(:name) }

  it "only accepts known kinds" do
    expect(build(:template, kind: "invoice")).not_to be_valid
  end

  it "scopes by kind" do
    lease_template = create(:template)
    amendment_template = create(:template, :amendment)

    expect(Template.for_lease).to contain_exactly(lease_template)
    expect(Template.for_amendment).to contain_exactly(amendment_template)
  end
end
