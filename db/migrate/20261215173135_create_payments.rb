class CreatePayments < ActiveRecord::Migration[8.1]
  def change
    create_table :payments do |t|
      t.references :sale, null: false, foreign_key: true
      t.decimal :amount, precision: 12, scale: 2, null: false
      t.string :method, null: false, default: "cash"
      t.date :paid_on, null: false
      t.timestamps
    end
  end
end
