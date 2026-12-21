class CreateTasks < ActiveRecord::Migration[8.1]
  def change
    create_table :tasks do |t|
      t.references :property, null: false, foreign_key: true

      # This will be a Rails enum, as that seems the easiest to change later on
      # if I want to make types per org or somehow editable.
      t.string :type, null: false
      t.string :details, null: false
      t.timestamp :completed_on

      t.timestamps
    end

    add_check_constraint :tasks, "kind IN ('maintenance', 'payment', 'complaint', 'inspection', 'utility_request')", name: "tasks_kind_check"
  end
end
