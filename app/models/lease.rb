# An agreement to rent a property. The terms themselves (rent, dates, deposit, ...)
# are in term_versions, because amendments may change them over time.
class Lease < ApplicationRecord
  belongs_to :property
  belongs_to :template
  belongs_to :renewed_from, class_name: "Lease", optional: true

  has_many :lease_parties
  # Term versions are deleted first: an amendment can't be destroyed
  # while a version points to it.
  has_many :term_versions, class_name: "LeaseTermVersion", dependent: :destroy
  has_many :amendments, class_name: "LeaseAmendment", dependent: :destroy
  has_one :current_terms, -> { current }, class_name: "LeaseTermVersion"

  enum :status, {
    draft: "draft",
    awaiting_signatures: "awaiting_signatures",
    active: "active",
    expired: "expired",
    terminated: "terminated",
    cancelled: "cancelled" # For leases never executed or rescinded prior to execution.
  }, validate: true

  validate :validate_template_owner
  validate :validate_template_kind

  private

  def validate_template_owner
    return unless template

    errors.add(:template, "must belong to the property's organization") unless template.organization_id == property&.organization_id
  end

  def validate_template_kind
    return unless template

    errors.add(:template, "must be a lease template") unless template.for_lease?
  end
end
