# A signed change to an existing lease, effective from a date. Executing an
# amendment that changes terms adds a LeaseTermVersion (see LeaseTermVersion.supersede!).
class LeaseAmendment < ApplicationRecord
  belongs_to :lease
  belongs_to :template

  # Once an amendment has produced terms, it's part of the lease's history.
  has_one :term_version, class_name: "LeaseTermVersion", dependent: :restrict_with_error

  enum :kind, {
    amendment: "amendment",
    termination: "termination"
  }, validate: true

  enum :status, {
    draft: "draft",
    awaiting_signatures: "awaiting_signatures",
    executed: "executed",
    cancelled: "cancelled"
  }, validate: true

  validates :effective_on, presence: true
  validates :executed_at, presence: true, if: :executed?
  validate :validate_template_owner
  validate :validate_template_kind

  private

  def validate_template_owner
    return unless template

    errors.add(:template, "must belong to the lease's organization") unless template.organization_id == lease&.property&.organization_id
  end

  def validate_template_kind
    return unless template

    errors.add(:template, "must be an amendment template") unless template.for_amendment?
  end
end
