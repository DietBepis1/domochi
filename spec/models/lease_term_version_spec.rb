require "rails_helper"

RSpec.describe LeaseTermVersion, type: :model do
  let(:lease) { create(:lease) }

  describe "generated columns" do
    it "derives currency, rent and due day from terms" do
      version = create(:lease_term_version, lease:).reload

      expect(version).to have_attributes(currency: "USD", rent_cents: 150_000, rent_due_day: 1)
    end
  end

  describe "schema validation" do
    it "accepts terms matching the schema" do
      expect(build(:lease_term_version, lease:)).to be_valid
    end

    it "rejects missing required terms" do
      version = build(:lease_term_version, lease:, terms: { currency: "USD" })

      expect(version).not_to be_valid
      expect(version.errors[:terms]).to include(a_string_matching(/rent_cents/))
    end

    it "rejects unknown terms" do
      version = build(:lease_term_version, lease:)
      version.terms = version.terms.merge("parking" => "B12")

      expect(version).not_to be_valid
    end

    it "rejects an unknown schema version" do
      version = build(:lease_term_version, lease:, schema_version: 999)

      expect(version).not_to be_valid
      expect(version.errors[:schema_version]).to be_present
    end
  end

  describe "database constraints" do
    it "rejects overlapping versions for the same lease" do
      create(:lease_term_version, lease:, effective_range: Date.new(2026, 1, 1)..)

      expect {
        create(:lease_term_version, lease:, effective_range: Date.new(2026, 6, 1)..)
      }.to raise_error(ActiveRecord::StatementInvalid, /lease_term_versions_no_overlap/)
    end

    it "allows the same range on different leases" do
      create(:lease_term_version, lease:)

      expect { create(:lease_term_version) }.not_to raise_error
    end

    it "rejects terms the generated columns can't cast, even past model validation" do
      version = build(:lease_term_version, lease:)
      version.terms = version.terms.merge("rent_cents" => "lots")

      expect { version.save!(validate: false) }.to raise_error(ActiveRecord::StatementInvalid)
    end
  end

  describe ".as_of" do
    it "finds the version whose range contains the date" do
      first = create(:lease_term_version, lease:, effective_range: Date.new(2026, 1, 1)...Date.new(2026, 7, 1))
      second = create(:lease_term_version, lease:, effective_range: Date.new(2026, 7, 1)..)

      expect(lease.term_versions.as_of(Date.new(2026, 6, 30))).to contain_exactly(first)
      expect(lease.term_versions.as_of(Date.new(2026, 7, 1))).to contain_exactly(second)
    end
  end

  describe ".supersede!" do
    it "closes the current version and starts a new one" do
      original = create(:lease_term_version, lease:)
      amendment = create(:lease_amendment, :executed, lease:)
      new_terms = original.terms.merge("rent_cents" => 160_000)

      replacement = described_class.supersede!(
        lease:, amendment:, effective_on: Date.new(2026, 7, 1),
        start_date: original.start_date, end_date: original.end_date, terms: new_terms
      )

      expect(original.reload.effective_range).to eq(Date.new(2026, 1, 1)...Date.new(2026, 7, 1))
      expect(replacement.reload).to have_attributes(rent_cents: 160_000, lease_amendment: amendment)
      expect(lease.term_versions.as_of(Date.new(2026, 8, 1))).to contain_exactly(replacement)
    end
  end

  describe "#all_terms" do
    it "merges the date columns into the terms" do
      version = build(:lease_term_version, lease:)

      expect(version.all_terms).to include("rent_cents" => 150_000, "start_date" => Date.new(2026, 1, 1))
    end
  end

  it "can't change its terms once saved" do
    version = create(:lease_term_version, lease:)

    expect { version.terms = {} }.to raise_error(ActiveRecord::ReadonlyAttributeError)
  end
end
