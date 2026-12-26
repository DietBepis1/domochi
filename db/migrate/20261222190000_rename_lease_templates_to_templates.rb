# Templates now cover more than leases (e.g. amendments), so the table is generic
# and each row says which kind of document it produces.
class RenameLeaseTemplatesToTemplates < ActiveRecord::Migration[8.1]
  def change
    rename_table :lease_templates, :templates

    # Existing rows are all lease templates; the default only backfills them.
    add_column :templates, :kind, :string, null: false, default: "lease"
    change_column_default :templates, :kind, from: "lease", to: nil
    add_check_constraint :templates, "kind IN ('lease', 'amendment')",
      name: "templates_kind_check"

    # Templates are always listed per organization and kind; this replaces the
    # single-column organization index.
    add_index :templates, [ :organization_id, :kind ]
    remove_index :templates, :organization_id
  end
end
