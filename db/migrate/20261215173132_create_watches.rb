class CreateWatches < ActiveRecord::Migration[8.1]
  def change
    create_table :watches do |t|
      t.string :code, null: false
      t.string :brand, null: false
      t.string :model
      t.string :reference_number
      t.string :serial_number
      t.string :year
      t.string :condition
      t.boolean :box, null: false, default: false
      t.boolean :papers, null: false, default: false
      t.decimal :cost_price, precision: 12, scale: 2, null: false, default: 0
      t.decimal :asking_price, precision: 12, scale: 2
      t.string :status, null: false, default: "in_stock"
      t.references :supplier, foreign_key: { to_table: :customers }
      t.references :purchase, foreign_key: true
      t.text :notes
      t.timestamps
    end
    add_index :watches, :code, unique: true
    add_index :watches, :serial_number, unique: true, where: "serial_number IS NOT NULL AND serial_number <> ''"
    add_index :watches, :status
    add_index :watches, :brand
  end
end
