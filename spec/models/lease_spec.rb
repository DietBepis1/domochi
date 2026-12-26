require "rails_helper"

RSpec.describe Lease, type: :model do
  it "requires a lease template" do
    lease = build(:lease)
    lease.template = create(:template, :amendment, organization: lease.property.organization)

    expect(lease).not_to be_valid
    expect(lease.errors[:template]).to include("must be a lease template")
  end

  it "requires the template to belong to the property's organization" do
    lease = build(:lease, template: create(:template))

    expect(lease).not_to be_valid
    expect(lease.errors[:template]).to include("must belong to the property's organization")
  end

  describe "#current_term_version" do
    it "is the version in effect today" do
      lease = create(:lease)
      create(:lease_term_version, lease:, effective_range: Date.new(2026, 1, 1)...Date.current)
      current = create(:lease_term_version, lease:, effective_range: Date.current..)

      expect(lease.current_terms).to eq(current)
    end
  end
end
