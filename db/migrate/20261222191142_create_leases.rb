# A lease's terms (rent, dates, deposit, ...) live in lease_term_versions, so they
# can change through amendments. This table holds only what amendments don't change.
class CreateLeases < ActiveRecord::Migration[8.1]
  def change
    create_table :leases do |t|
      t.references :property, null: false, foreign_key: true
      t.references :template, null: false, foreign_key: true
      t.references :renewed_from, null: true, foreign_key: { to_table: :leases }

      t.string :status, null: false, default: "draft"
      t.datetime :executed_at
      t.datetime :ended_at

      t.timestamps
    end

    add_check_constraint :leases, "status IN ('draft', 'awaiting_signatures', 'active', 'expired', 'terminated', 'cancelled')", name: "leases_status_check"
  end
end
