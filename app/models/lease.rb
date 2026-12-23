class Lease < ApplicationRecord
  has_many :lease_parties

  enum :status, {
    draft: "draft",
    awaiting_signatures: "awaiting_signatures",
    active: "active",
    expired: "expired"
    terminated: "terminated"
  }
end
