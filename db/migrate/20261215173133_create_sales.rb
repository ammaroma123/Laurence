class CreateSales < ActiveRecord::Migration[8.1]
  def change
    create_table :sales do |t|
      t.string :number, null: false
      t.references :customer, null: false, foreign_key: true
      t.date :sold_on, null: false
      t.string :payment_method, null: false, default: "cash"
      t.string :status, null: false, default: "unpaid"
      t.decimal :total, precision: 12, scale: 2, null: false, default: 0
      t.text :notes
      t.references :user, foreign_key: true
      t.timestamps
    end
    add_index :sales, :number, unique: true
  end
end
