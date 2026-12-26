class Organization < ApplicationRecord
  has_many :properties, dependent: :destroy
  has_many :templates, dependent: :destroy
  has_many :users, dependent: :nullify

  normalizes :name, :address_line_1, :city, :region, :postal_code, with: ->(value) { value.strip }
  # A blank second line is stored as NULL rather than "".
  normalizes :address_line_2, with: ->(value) { value.strip.presence }
  normalizes :country, with: ->(value) { value.strip.upcase }

  validates :name, presence: true, length: { maximum: 255 }
  validates :address_line_1, :city, :region, :postal_code, presence: true
  # ISO 3166-1 alpha-2, e.g. "US", "CA", matching how properties store country.
  validates :country, presence: true, format: { with: /\A[A-Z]{2}\z/, message: "must be a two-letter country code" }
end
