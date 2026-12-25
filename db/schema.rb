# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_12_24_162123) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "btree_gist"
  enable_extension "pg_catalog.plpgsql"

  create_table "lease_amendments", force: :cascade do |t|
    t.bigint "lease_id", null: false
    t.bigint "template_id", null: false
    t.string "kind", default: "amendment", null: false
    t.string "status", default: "draft", null: false
    t.date "effective_on", null: false
    t.text "description"
    t.datetime "executed_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["lease_id"], name: "index_lease_amendments_on_lease_id"
    t.index ["template_id"], name: "index_lease_amendments_on_template_id"
    t.check_constraint "kind::text = ANY (ARRAY['amendment'::character varying, 'termination'::character varying]::text[])", name: "lease_amendments_kind_check"
    t.check_constraint "status::text <> 'executed'::text OR executed_at IS NOT NULL", name: "lease_amendments_executed_at_present"
    t.check_constraint "status::text = ANY (ARRAY['draft'::character varying, 'awaiting_signatures'::character varying, 'executed'::character varying, 'cancelled'::character varying]::text[])", name: "lease_amendments_status_check"
  end

  create_table "lease_term_versions", force: :cascade do |t|
    t.bigint "lease_id", null: false
    t.bigint "lease_amendment_id"
    t.integer "schema_version", null: false
    t.daterange "effective_range", null: false
    t.date "start_date", null: false
    t.date "end_date"
    t.jsonb "terms", default: {}, null: false
    t.virtual "currency", type: :string, null: false, as: "(terms ->> 'currency'::text)", stored: true
    t.virtual "rent_cents", type: :bigint, null: false, as: "((terms ->> 'rent_cents'::text))::bigint", stored: true
    t.virtual "rent_due_day", type: :integer, null: false, as: "((terms ->> 'rent_due_day'::text))::integer", stored: true
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["end_date"], name: "index_lease_term_versions_on_end_date"
    t.index ["lease_amendment_id"], name: "index_lease_term_versions_on_lease_amendment_id", unique: true
    t.index ["lease_id"], name: "index_lease_term_versions_on_lease_id"
    t.index ["rent_due_day"], name: "index_lease_term_versions_on_rent_due_day"
    t.check_constraint "NOT lower_inf(effective_range)", name: "lease_term_versions_effective_range_has_start"
    t.check_constraint "currency::text ~ '^[A-Z]{3}$'::text", name: "lease_term_versions_currency_iso_code"
    t.check_constraint "end_date IS NULL OR end_date >= start_date", name: "lease_term_versions_end_after_start"
    t.check_constraint "jsonb_typeof(terms) = 'object'::text", name: "lease_term_versions_terms_is_object"
    t.check_constraint "rent_cents >= 0", name: "lease_term_versions_rent_cents_non_negative"
    t.check_constraint "rent_due_day >= 1 AND rent_due_day <= 31", name: "lease_term_versions_rent_due_day_valid"
    t.exclusion_constraint "lease_id WITH =, effective_range WITH &&", using: :gist, name: "lease_term_versions_no_overlap"
  end

  create_table "leases", force: :cascade do |t|
    t.bigint "property_id", null: false
    t.bigint "template_id", null: false
    t.bigint "renewed_from_id"
    t.string "status", default: "draft", null: false
    t.datetime "executed_at"
    t.datetime "ended_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["property_id"], name: "index_leases_on_property_id"
    t.index ["renewed_from_id"], name: "index_leases_on_renewed_from_id"
    t.index ["template_id"], name: "index_leases_on_template_id"
    t.check_constraint "status::text = ANY (ARRAY['draft'::character varying, 'awaiting_signatures'::character varying, 'active'::character varying, 'expired'::character varying, 'terminated'::character varying, 'cancelled'::character varying]::text[])", name: "leases_status_check"
  end

  create_table "organizations", force: :cascade do |t|
    t.string "name", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "address_line_1", null: false
    t.string "address_line_2"
    t.string "city", null: false
    t.string "region", null: false
    t.string "country", null: false
    t.string "postal_code", null: false
  end

  create_table "properties", force: :cascade do |t|
    t.bigint "organization_id", null: false
    t.string "address_line_1", null: false
    t.string "address_line_2", null: false
    t.string "city", null: false
    t.string "region", null: false
    t.string "country", null: false
    t.string "postal_code", null: false
    t.json "data", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["organization_id"], name: "index_properties_on_organization_id"
  end

  create_table "sessions", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "ip_address"
    t.string "user_agent"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_sessions_on_user_id"
  end

  create_table "tasks", force: :cascade do |t|
    t.bigint "property_id", null: false
    t.string "kind", null: false
    t.string "details", null: false
    t.datetime "completed_at", precision: nil
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["property_id"], name: "index_tasks_on_property_id"
    t.check_constraint "kind::text = ANY (ARRAY['maintenance'::character varying, 'payment'::character varying, 'complaint'::character varying, 'inspection'::character varying, 'utility_request'::character varying]::text[])", name: "tasks_kind_check"
  end

  create_table "templates", force: :cascade do |t|
    t.bigint "organization_id", null: false
    t.string "name", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "kind", null: false
    t.index ["organization_id", "kind"], name: "index_templates_on_organization_id_and_kind"
    t.check_constraint "kind::text = ANY (ARRAY['lease'::character varying, 'amendment'::character varying]::text[])", name: "templates_kind_check"
  end

  create_table "users", force: :cascade do |t|
    t.string "email_address", null: false
    t.string "password_digest", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "organization_id"
    t.string "first_name", null: false
    t.string "middle_name"
    t.string "last_name"
    t.string "phone_number"
    t.string "role", null: false
    t.index ["email_address"], name: "index_users_on_email_address", unique: true
    t.index ["organization_id"], name: "index_users_on_organization_id"
    t.check_constraint "role::text = ANY (ARRAY['admin'::character varying, 'manager'::character varying, 'tenant'::character varying]::text[])", name: "users_role_check"
  end

  add_foreign_key "lease_amendments", "leases"
  add_foreign_key "lease_amendments", "templates"
  add_foreign_key "lease_term_versions", "lease_amendments"
  add_foreign_key "lease_term_versions", "leases"
  add_foreign_key "leases", "leases", column: "renewed_from_id"
  add_foreign_key "leases", "properties"
  add_foreign_key "leases", "templates"
  add_foreign_key "properties", "organizations"
  add_foreign_key "sessions", "users"
  add_foreign_key "tasks", "properties"
  add_foreign_key "templates", "organizations"
  add_foreign_key "users", "organizations"
end
