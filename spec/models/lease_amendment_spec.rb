require "rails_helper"

RSpec.describe LeaseAmendment, type: :model do
  it "requires an amendment template" do
    amendment = build(:lease_amendment)
    amendment.template = create(:template, organization: amendment.lease.property.organization)

    expect(amendment).not_to be_valid
    expect(amendment.errors[:template]).to include("must be an amendment template")
  end

  it "requires the template to belong to the lease's organization" do
    amendment = build(:lease_amendment, template: create(:template, :amendment))

    expect(amendment).not_to be_valid
    expect(amendment.errors[:template]).to include("must belong to the lease's organization")
  end

  it "requires executed_at once executed" do
    expect(build(:lease_amendment, status: "executed", executed_at: nil)).not_to be_valid
  end

  it "can't be destroyed once it has produced terms" do
    amendment = create(:lease_amendment, :executed)
    create(:lease_term_version, lease: amendment.lease, lease_amendment: amendment)

    expect(amendment.destroy).to be(false)
  end
end
