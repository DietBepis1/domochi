# A signed change to an existing lease, effective from a date: a change of terms or
# an early termination. The resulting terms are stored in lease_term_versions.
class CreateLeaseAmendments < ActiveRecord::Migration[8.1]
  def change
    create_table :lease_amendments do |t|
      t.references :lease, null: false, foreign_key: true
      t.references :template, null: false, foreign_key: true

      t.string :kind, null: false, default: "amendment"
      t.string :status, null: false, default: "draft"
      t.date :effective_on, null: false
      t.text :description
      t.datetime :executed_at

      t.timestamps
    end

    add_check_constraint :lease_amendments, "kind IN ('amendment', 'termination')",
      name: "lease_amendments_kind_check"
    add_check_constraint :lease_amendments, "status IN ('draft', 'awaiting_signatures', 'executed', 'cancelled')",
      name: "lease_amendments_status_check"
    add_check_constraint :lease_amendments, "status <> 'executed' OR executed_at IS NOT NULL",
      name: "lease_amendments_executed_at_present"
  end
end
