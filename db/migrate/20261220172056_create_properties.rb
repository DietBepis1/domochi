class CreateProperties < ActiveRecord::Migration[8.1]
  def change
    create_table :properties do |t|
      t.references :organization, null: false, foreign_key: true

      t.string :address_line_1, null: false
      t.string :address_line_2, null: false
      t.string :city, null: false
      t.string :region, null: false
      t.string :country, null: false
      t.string :postal_code, null: false
      t.json :data, null: false

      t.timestamps
    end
  end
end
