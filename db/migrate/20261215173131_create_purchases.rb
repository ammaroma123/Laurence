class CreatePurchases < ActiveRecord::Migration[8.1]
  def change
    create_table :purchases do |t|
      t.string :number, null: false
      t.references :supplier, null: false, foreign_key: { to_table: :customers }
      t.date :purchased_on, null: false
      t.string :payment_method, null: false, default: "cash"
      t.decimal :total, precision: 12, scale: 2, null: false, default: 0
      t.text :notes
      t.references :user, foreign_key: true
      t.timestamps
    end
    add_index :purchases, :number, unique: true
  end
end
