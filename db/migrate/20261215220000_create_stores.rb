# Several shops in one system, kept apart: every record belongs to one store.
# A store has branches (cities where its stock sits, each with its own currency)
# and its own code series.
class CreateStores < ActiveRecord::Migration[8.1]
  SCOPED = %i[items purchases sales sale_returns expenses count_sheets movements].freeze

  def up
    create_table :stores do |t|
      t.string :name, null: false
      t.string :name_ar
      t.string :accent, null: false, default: "blue"
      t.string :address
      t.string :address_ar
      t.string :phone
      t.text :invoice_terms
      t.text :invoice_terms_ar
      t.string :invoice_prefix, null: false, default: "INV"
      t.boolean :uses_shelf_map, null: false, default: false
      t.integer :position, null: false, default: 0
      t.timestamps
    end

    create_table :branches do |t|
      t.references :store, null: false, foreign_key: true
      t.string :name, null: false
      t.string :currency, null: false, default: "QAR"
      t.decimal :rate_to_qar, precision: 14, scale: 6, null: false, default: 1
      t.integer :position, null: false, default: 0
      t.timestamps
    end

    create_table :code_series do |t|
      t.references :store, null: false, foreign_key: true
      t.string :code, null: false
      t.string :name, null: false
      t.string :category, null: false
      t.string :ownership, null: false, default: "own"
      t.references :supplier, foreign_key: { to_table: :customers }
      t.integer :position, null: false, default: 0
      t.timestamps
    end
    add_index :code_series, :code, unique: true

    SCOPED.each { |table| add_reference table, :store, foreign_key: true }
    add_reference :items, :branch, foreign_key: true
    add_reference :users, :store, foreign_key: true

    # Move today's single shop (Laurence) into the first store.
    s = select_one("SELECT * FROM settings ORDER BY id LIMIT 1") || {}
    store_id = insert(<<~SQL.squish)
      INSERT INTO stores (name, name_ar, accent, address, address_ar, phone, invoice_terms, invoice_terms_ar, uses_shelf_map, created_at, updated_at)
      VALUES (#{quote(s["shop_name"].presence || "Laurence")}, #{quote(s["shop_name_ar"])}, #{quote(s["accent"].presence || "blue")},
              #{quote(s["address"])}, #{quote(s["address_ar"])}, #{quote(s["phone"])}, #{quote(s["invoice_terms"])}, #{quote(s["invoice_terms_ar"])},
              TRUE, NOW(), NOW())
    SQL
    branch_id = insert("INSERT INTO branches (store_id, name, currency, created_at, updated_at) VALUES (#{store_id}, 'Sheraton Grand Doha', 'QAR', NOW(), NOW())")

    laurence = {
      "LJ-J" => [ "Shop jewelry", "jewelry", "own", nil ], "LJ-CJ" => [ "Consignment jewelry", "jewelry", "consignment", nil ],
      "LJ-CBJ" => [ "Consignment branded jewelry", "branded_jewelry", "consignment", nil ],
      "LJ-J-SR" => [ "Jewelry from Samer Rajeh", "jewelry", "supplier", "SR" ], "LJ-W-SR" => [ "Watches from Samer Rajeh", "watch", "supplier", "SR" ],
      "LJ-BJ-SR" => [ "Branded jewelry from Samer Rajeh", "branded_jewelry", "supplier", "SR" ], "LJ-J-DAV" => [ "Jewelry from Davio", "jewelry", "supplier", "DAV" ]
    }
    names = { "SR" => "Samer Rajeh", "DAV" => "Davio" }
    laurence.each_with_index do |(code, (name, category, ownership, sup)), i|
      supplier_id = nil
      if sup
        supplier_id = select_value("SELECT id FROM customers WHERE supplier_code = #{quote(sup)}") ||
                      insert("INSERT INTO customers (name, supplier_code, created_at, updated_at) VALUES (#{quote(names[sup])}, #{quote(sup)}, NOW(), NOW())")
      end
      execute <<~SQL.squish
        INSERT INTO code_series (store_id, code, name, category, ownership, supplier_id, position, created_at, updated_at)
        VALUES (#{store_id}, #{quote(code)}, #{quote(name)}, #{quote(category)}, #{quote(ownership)}, #{supplier_id || 'NULL'}, #{i}, NOW(), NOW())
      SQL
    end

    SCOPED.each { |table| execute "UPDATE #{table} SET store_id = #{store_id}" }
    execute "UPDATE items SET branch_id = #{branch_id}"
    execute "UPDATE users SET store_id = #{store_id} WHERE role <> 'owner'"
    %w[sale return purchase].each { |n| execute "UPDATE counters SET name = '#{n}:#{store_id}' WHERE name = '#{n}'" }
    SCOPED.each { |table| change_column_null table, :store_id, false }
    change_column_null :items, :branch_id, false
  end

  def down
    %w[sale return purchase].each { |n| execute "UPDATE counters SET name = '#{n}' WHERE name LIKE '#{n}:%'" }
    remove_reference :users, :store
    remove_reference :items, :branch
    SCOPED.each { |table| remove_reference table, :store }
    drop_table :code_series
    drop_table :branches
    drop_table :stores
  end

  private

  def quote(v) = connection.quote(v)
end
