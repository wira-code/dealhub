class CreateStores < ActiveRecord::Migration[8.1]
  def change
    create_table :stores do |t|
      t.string :name
      t.text :address
      t.string :telephone
      t.string :image
      t.references :user, null: false, foreign_key: true

      t.timestamps
    end
  end
end
