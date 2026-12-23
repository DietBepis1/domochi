class CreateLeases < ActiveRecord::Migration[8.1]
  def change
    create_table :leases do |t|
      t.references :property, null: false, foreign_key: true
      t.references :lease_template, null: false, foreign_key: true
      t.references :renewed_from, null: true, foreign_key: { to_table: :leases }

      t.date :start_date, null: false
      t.date :end_date, null: false
      t.bigint :rent_amount, null: false
      t.bigint :deposit_amount, null: false
      t.boolean :deposit_refundable, null: false, default: true
      t.boolean :pets_allowed, null: false, default: false
      t.jsonb :additional_terms
      t.string :status, null: false, default: 'draft'
      t.timestamp :ended_at

      t.timestamps
    end

    add_check_constraint :leases, "status IN ('draft', 'awaiting_signatures', 'active', 'expired', 'terminated')", name: "leases_status_check"
  end
end
