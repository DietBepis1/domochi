# A document template an organization writes once and reuses: a lease, or an
# amendment to one. kind says which document it produces.
class Template < ApplicationRecord
  belongs_to :organization

  has_many :leases, dependent: :restrict_with_error
  has_many :lease_amendments, dependent: :restrict_with_error

  # Prefixed so the predicates read clearly: template.for_lease?, Template.for_amendment
  enum :kind, {
    lease: "lease",
    amendment: "amendment"
  }, prefix: :for, validate: true

  validates :name, presence: true
end
