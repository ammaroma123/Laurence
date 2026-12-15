class StoreUniqueNumbers < ActiveRecord::Migration[8.1]
  def change
    { sales: :number, purchases: :number, sale_returns: :number, count_sheets: :counted_on }.each do |table, col|
      remove_index table, col, unique: true
      add_index table, [ :store_id, col ], unique: true
    end
    drop_table :settings do |t|
      t.string :shop_name, null: false, default: "Laurence"
      t.string :accent, null: false, default: "blue"
      t.string :address
      t.string :phone
      t.string :shop_name_ar
      t.string :address_ar
      t.text :invoice_terms
      t.text :invoice_terms_ar
      t.timestamps
    end
  end
end
