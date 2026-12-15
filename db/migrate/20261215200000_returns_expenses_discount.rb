class ReturnsExpensesDiscount < ActiveRecord::Migration[8.1]
  def change
    add_column :sales, :discount, :decimal, precision: 12, scale: 2, null: false, default: 0

    change_table :settings do |t|
      t.string :shop_name_ar
      t.string :address_ar
      t.text :invoice_terms
      t.text :invoice_terms_ar
    end

    create_table :sale_returns do |t|
      t.string :number, null: false
      t.references :sale, null: false, foreign_key: true
      t.date :returned_on, null: false
      t.text :reason
      t.decimal :refund_amount, precision: 12, scale: 2, null: false, default: 0
      t.string :refund_method, null: false, default: "cash"
      t.references :user, foreign_key: true
      t.timestamps
    end
    add_index :sale_returns, :number, unique: true

    create_table :return_items do |t|
      t.references :sale_return, null: false, foreign_key: true
      t.references :item, null: false, foreign_key: true
      t.decimal :price, precision: 12, scale: 2, null: false, default: 0
      t.string :back_to_location
      t.timestamps
    end

    create_table :expenses do |t|
      t.date :spent_on, null: false
      t.string :category, null: false
      t.string :description
      t.decimal :amount, precision: 12, scale: 2, null: false
      t.string :paid_by, null: false, default: "cash"
      t.references :user, foreign_key: true
      t.timestamps
    end
    add_index :expenses, :spent_on
  end
end
