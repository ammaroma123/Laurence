class CreateSaleItems < ActiveRecord::Migration[8.1]
  def change
    create_table :sale_items do |t|
      t.references :sale, null: false, foreign_key: true
      t.references :watch, null: false, foreign_key: true
      t.decimal :price, precision: 12, scale: 2, null: false, default: 0
      t.timestamps
    end
  end
end
