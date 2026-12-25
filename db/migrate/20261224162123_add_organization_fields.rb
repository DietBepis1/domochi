class AddOrganizationFields < ActiveRecord::Migration[8.1]
  def change
    change_table :organizations do |t|
      t.string :address_line_1, null: false
      t.string :address_line_2
      t.string :city, null: false
      t.string :region, null: false
      t.string :country, null: false
      t.string :postal_code, null: false
    end
  end
end
