class AddUserFields < ActiveRecord::Migration[8.1]
  def change
    change_table :users do |t|
      t.string :first_name, null: false
      t.string :middle_name
      t.string :last_name
      t.string :phone_number
      t.string :role, null: false
    end

    add_check_constraint :users, "role IN ('admin', 'manager', 'tenant')", name: "users_role_check"
  end
end
