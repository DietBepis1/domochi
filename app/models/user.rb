class User < ApplicationRecord
  # autosave: a new organization (built at sign-up) is validated and saved with the
  # user, in one transaction; its errors appear on the user as "organization.<field>".
  belongs_to :organization, optional: true, autosave: true

  has_secure_password
  has_many :sessions, dependent: :destroy

  normalizes :email_address, with: ->(e) { e.strip.downcase }

  validates :email_address, presence: true, uniqueness: true,
    format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :password, length: { minimum: 8 }, allow_nil: true
  validates :first_name, presence: true

  enum :role, {
    admin: "admin",
    manager: "manager",
    tenant: "tenant"
  }
end
