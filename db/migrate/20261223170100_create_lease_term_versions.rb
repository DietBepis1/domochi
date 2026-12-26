# Each row is a complete snapshot of a lease's terms, in effect for effective_range.
# The original terms have no amendment; each executed amendment adds a new row and
# closes the previous one. "Terms as of date X" is the one row whose range contains X.
class CreateLeaseTermVersions < ActiveRecord::Migration[8.1]
  def change
    # Lets the exclusion constraint combine = on bigint with && on ranges.
    enable_extension "btree_gist"

    create_table :lease_term_versions do |t|
      t.references :lease, null: false, foreign_key: true
      t.references :lease_amendment, foreign_key: true, index: { unique: true } # null = original terms

      t.integer :schema_version, null: false
      t.daterange :effective_range, null: false # [start, end); unbounded end = still in effect

      # The lease's agreed term. Kept as columns because they're queried and compared
      # constantly, and text->date casts can't be used in generated columns.
      t.date :start_date, null: false
      t.date :end_date # null = month-to-month

      # Every other term, validated against app/schemas/lease_terms/v<schema_version>.json.
      t.jsonb :terms, null: false, default: {}

      # Derived from terms by Postgres on every write, so they can't drift.
      t.virtual :currency, type: :string, null: false, stored: true,
        as: "(terms->>'currency')"
      t.virtual :rent_cents, type: :bigint, null: false, stored: true,
        as: "((terms->>'rent_cents')::bigint)"
      t.virtual :rent_due_day, type: :integer, null: false, stored: true,
        as: "((terms->>'rent_due_day')::integer)"

      t.timestamps
    end

    # A lease never has two versions in effect on the same day.
    add_exclusion_constraint :lease_term_versions, "lease_id WITH =, effective_range WITH &&",
      using: :gist, name: "lease_term_versions_no_overlap"

    add_check_constraint :lease_term_versions, "jsonb_typeof(terms) = 'object'",
      name: "lease_term_versions_terms_is_object"
    add_check_constraint :lease_term_versions, "NOT lower_inf(effective_range)",
      name: "lease_term_versions_effective_range_has_start"
    add_check_constraint :lease_term_versions, "end_date IS NULL OR end_date >= start_date",
      name: "lease_term_versions_end_after_start"
    add_check_constraint :lease_term_versions, "currency ~ '^[A-Z]{3}$'",
      name: "lease_term_versions_currency_iso_code"
    add_check_constraint :lease_term_versions, "rent_cents >= 0",
      name: "lease_term_versions_rent_cents_non_negative"
    add_check_constraint :lease_term_versions, "rent_due_day BETWEEN 1 AND 31",
      name: "lease_term_versions_rent_due_day_valid"

    add_index :lease_term_versions, :rent_due_day
    add_index :lease_term_versions, :end_date
  end
end
