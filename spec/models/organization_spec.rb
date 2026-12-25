require "rails_helper"

RSpec.describe Organization, type: :model do
  subject { build(:organization) }

  it { is_expected.to have_many(:properties).dependent(:destroy) }
  it { is_expected.to have_many(:templates).dependent(:destroy) }
  it { is_expected.to have_many(:users).dependent(:nullify) }

  it { is_expected.to validate_presence_of(:name) }
  it { is_expected.to validate_length_of(:name).is_at_most(255) }
  it { is_expected.to validate_presence_of(:address_line_1) }
  it { is_expected.to validate_presence_of(:city) }
  it { is_expected.to validate_presence_of(:region) }
  it { is_expected.to validate_presence_of(:postal_code) }
  it { is_expected.to validate_presence_of(:country) }
  it { is_expected.not_to validate_presence_of(:address_line_2) }

  it "rejects country names and three-letter codes" do
    expect(build(:organization, country: "United States")).not_to be_valid
    expect(build(:organization, country: "USA")).not_to be_valid
  end

  describe "normalization" do
    it "strips whitespace" do
      organization = build(:organization, name: "  Acme Rentals  ", city: " Springfield ")

      expect(organization).to have_attributes(name: "Acme Rentals", city: "Springfield")
    end

    it "upcases the country code" do
      expect(build(:organization, country: " us ").country).to eq("US")
    end

    it "stores a blank second address line as nil" do
      expect(build(:organization, address_line_2: "   ").address_line_2).to be_nil
    end
  end
end
