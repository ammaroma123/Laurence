class ItemsCodesLocations < ActiveRecord::Migration[8.1]
  def change
    rename_table :watches, :items
    rename_column :sale_items, :watch_id, :item_id

    change_table :items do |t|
      t.string :category, null: false, default: "watch"   # jewelry, watch, branded_jewelry
      t.string :series                                      # LJ-J, LJ-W-SR ...
      t.integer :series_number
      t.string :ownership, null: false, default: "own"      # own, consignment, supplier
      t.string :receipt_number                              # consignment receipt
      t.string :jewelry_type                                # ring, necklace ...
      t.string :karat
      t.decimal :weight_grams, precision: 10, scale: 3
      t.string :stones
      t.string :location
    end
    change_column_null :items, :brand, true
    add_index :items, [ :series, :series_number ], unique: true
    add_index :items, :location

    add_column :customers, :supplier_code, :string
    add_index :customers, :supplier_code, unique: true, where: "supplier_code IS NOT NULL"

    create_table :movements do |t|
      t.references :item, null: false, foreign_key: true
      t.string :reason, null: false                 # S, R, RS, M
      t.string :from_location
      t.string :to_location
      t.text :details                               # customer, repairer, invoice no.
      t.references :sale, foreign_key: true
      t.references :taken_by, foreign_key: { to_table: :users }
      t.date :taken_on, null: false
      t.date :closed_on
      t.string :back_to_location
      t.references :checked_by, foreign_key: { to_table: :users }
      t.timestamps
    end
    add_index :movements, :closed_on

    create_table :count_sheets do |t|
      t.date :counted_on, null: false
      t.datetime :closed_at
      t.references :closed_by, foreign_key: { to_table: :users }
      t.datetime :owner_checked_at
      t.references :owner_checked_by, foreign_key: { to_table: :users }
      t.timestamps
    end
    add_index :count_sheets, :counted_on, unique: true

    create_table :location_counts do |t|
      t.references :count_sheet, null: false, foreign_key: true
      t.string :location, null: false
      t.integer :expected, null: false, default: 0
      t.integer :morning_count
      t.references :morning_by, foreign_key: { to_table: :users }
      t.integer :evening_count
      t.references :evening_by, foreign_key: { to_table: :users }
      t.text :note
      t.timestamps
    end
    add_index :location_counts, [ :count_sheet_id, :location ], unique: true
  end
end
