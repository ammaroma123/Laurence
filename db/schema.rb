# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_12_16_180000) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "active_storage_attachments", force: :cascade do |t|
    t.string "name", null: false
    t.string "record_type", null: false
    t.bigint "record_id", null: false
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.string "key", null: false
    t.string "filename", null: false
    t.string "content_type"
    t.text "metadata"
    t.string "service_name", null: false
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.datetime "created_at", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "branches", force: :cascade do |t|
    t.bigint "store_id", null: false
    t.string "name", null: false
    t.string "currency", default: "QAR", null: false
    t.decimal "rate_to_qar", precision: 14, scale: 6, default: "1.0", null: false
    t.integer "position", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["store_id"], name: "index_branches_on_store_id"
  end

  create_table "code_series", force: :cascade do |t|
    t.bigint "store_id", null: false
    t.string "code", null: false
    t.string "name", null: false
    t.string "category", null: false
    t.string "ownership", default: "own", null: false
    t.bigint "supplier_id"
    t.integer "position", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["code"], name: "index_code_series_on_code", unique: true
    t.index ["store_id"], name: "index_code_series_on_store_id"
    t.index ["supplier_id"], name: "index_code_series_on_supplier_id"
  end

  create_table "count_sheets", force: :cascade do |t|
    t.date "counted_on", null: false
    t.datetime "closed_at"
    t.bigint "closed_by_id"
    t.datetime "owner_checked_at"
    t.bigint "owner_checked_by_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "store_id", null: false
    t.index ["closed_by_id"], name: "index_count_sheets_on_closed_by_id"
    t.index ["owner_checked_by_id"], name: "index_count_sheets_on_owner_checked_by_id"
    t.index ["store_id", "counted_on"], name: "index_count_sheets_on_store_id_and_counted_on", unique: true
    t.index ["store_id"], name: "index_count_sheets_on_store_id"
  end

  create_table "counters", force: :cascade do |t|
    t.string "name", null: false
    t.integer "value", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_counters_on_name", unique: true
  end

  create_table "customers", force: :cascade do |t|
    t.string "name", null: false
    t.string "phone"
    t.string "email"
    t.string "national_id"
    t.string "address"
    t.text "notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "supplier_code"
    t.string "id_type"
    t.date "id_expires_on"
    t.index ["name"], name: "index_customers_on_name"
    t.index ["phone"], name: "index_customers_on_phone"
    t.index ["supplier_code"], name: "index_customers_on_supplier_code", unique: true, where: "(supplier_code IS NOT NULL)"
  end

  create_table "expense_categories", force: :cascade do |t|
    t.string "name", null: false
    t.bigint "parent_id"
    t.integer "position", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["parent_id"], name: "index_expense_categories_on_parent_id"
  end

  create_table "expenses", force: :cascade do |t|
    t.date "spent_on", null: false
    t.string "category", null: false
    t.string "description"
    t.decimal "amount", precision: 12, scale: 2, null: false
    t.string "paid_by", default: "cash", null: false
    t.bigint "user_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "store_id", null: false
    t.string "subcategory"
    t.index ["spent_on"], name: "index_expenses_on_spent_on"
    t.index ["store_id"], name: "index_expenses_on_store_id"
    t.index ["user_id"], name: "index_expenses_on_user_id"
  end

  create_table "holders", force: :cascade do |t|
    t.bigint "branch_id", null: false
    t.bigint "parent_id"
    t.string "name", null: false
    t.string "phone"
    t.text "notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["branch_id"], name: "index_holders_on_branch_id"
    t.index ["parent_id"], name: "index_holders_on_parent_id"
  end

  create_table "item_costs", force: :cascade do |t|
    t.bigint "item_id", null: false
    t.string "description", null: false
    t.decimal "amount", precision: 12, scale: 2, null: false
    t.date "spent_on", null: false
    t.bigint "user_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["item_id"], name: "index_item_costs_on_item_id"
    t.index ["user_id"], name: "index_item_costs_on_user_id"
  end

  create_table "items", force: :cascade do |t|
    t.string "code", null: false
    t.string "brand"
    t.string "model"
    t.string "reference_number"
    t.string "serial_number"
    t.string "year"
    t.string "condition"
    t.boolean "box", default: false, null: false
    t.boolean "papers", default: false, null: false
    t.decimal "cost_price", precision: 12, scale: 2, default: "0.0", null: false
    t.decimal "asking_price", precision: 12, scale: 2
    t.string "status", default: "in_stock", null: false
    t.bigint "supplier_id"
    t.bigint "purchase_id"
    t.text "notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "category", default: "watch", null: false
    t.string "series"
    t.integer "series_number"
    t.string "ownership", default: "own", null: false
    t.string "receipt_number"
    t.string "jewelry_type"
    t.string "karat"
    t.decimal "weight_grams", precision: 10, scale: 3
    t.string "stones"
    t.string "location"
    t.bigint "store_id", null: false
    t.bigint "branch_id", null: false
    t.bigint "holder_id"
    t.decimal "diamond_carat", precision: 8, scale: 3
    t.string "diamond_clarity"
    t.string "diamond_color"
    t.index ["branch_id"], name: "index_items_on_branch_id"
    t.index ["brand"], name: "index_items_on_brand"
    t.index ["code"], name: "index_items_on_code", unique: true
    t.index ["holder_id"], name: "index_items_on_holder_id"
    t.index ["location"], name: "index_items_on_location"
    t.index ["purchase_id"], name: "index_items_on_purchase_id"
    t.index ["serial_number"], name: "index_items_on_serial_number", unique: true, where: "((serial_number IS NOT NULL) AND ((serial_number)::text <> ''::text))"
    t.index ["series", "series_number"], name: "index_items_on_series_and_series_number", unique: true
    t.index ["status"], name: "index_items_on_status"
    t.index ["store_id"], name: "index_items_on_store_id"
    t.index ["supplier_id"], name: "index_items_on_supplier_id"
  end

  create_table "location_counts", force: :cascade do |t|
    t.bigint "count_sheet_id", null: false
    t.string "location", null: false
    t.integer "expected", default: 0, null: false
    t.integer "morning_count"
    t.bigint "morning_by_id"
    t.integer "evening_count"
    t.bigint "evening_by_id"
    t.text "note"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["count_sheet_id", "location"], name: "index_location_counts_on_count_sheet_id_and_location", unique: true
    t.index ["count_sheet_id"], name: "index_location_counts_on_count_sheet_id"
    t.index ["evening_by_id"], name: "index_location_counts_on_evening_by_id"
    t.index ["morning_by_id"], name: "index_location_counts_on_morning_by_id"
  end

  create_table "movements", force: :cascade do |t|
    t.bigint "item_id", null: false
    t.string "reason", null: false
    t.string "from_location"
    t.string "to_location"
    t.text "details"
    t.bigint "sale_id"
    t.bigint "taken_by_id"
    t.date "taken_on", null: false
    t.date "closed_on"
    t.string "back_to_location"
    t.bigint "checked_by_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "store_id", null: false
    t.index ["checked_by_id"], name: "index_movements_on_checked_by_id"
    t.index ["closed_on"], name: "index_movements_on_closed_on"
    t.index ["item_id"], name: "index_movements_on_item_id"
    t.index ["sale_id"], name: "index_movements_on_sale_id"
    t.index ["store_id"], name: "index_movements_on_store_id"
    t.index ["taken_by_id"], name: "index_movements_on_taken_by_id"
  end

  create_table "payments", force: :cascade do |t|
    t.bigint "sale_id", null: false
    t.decimal "amount", precision: 12, scale: 2, null: false
    t.string "method", default: "cash", null: false
    t.date "paid_on", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.date "bank_received_on"
    t.decimal "bank_amount", precision: 12, scale: 2
    t.bigint "fee_expense_id"
    t.index ["fee_expense_id"], name: "index_payments_on_fee_expense_id"
    t.index ["sale_id"], name: "index_payments_on_sale_id"
  end

  create_table "purchases", force: :cascade do |t|
    t.string "number", null: false
    t.bigint "supplier_id", null: false
    t.date "purchased_on", null: false
    t.string "payment_method", default: "cash", null: false
    t.decimal "total", precision: 12, scale: 2, default: "0.0", null: false
    t.text "notes"
    t.bigint "user_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "store_id", null: false
    t.index ["store_id", "number"], name: "index_purchases_on_store_id_and_number", unique: true
    t.index ["store_id"], name: "index_purchases_on_store_id"
    t.index ["supplier_id"], name: "index_purchases_on_supplier_id"
    t.index ["user_id"], name: "index_purchases_on_user_id"
  end

  create_table "return_items", force: :cascade do |t|
    t.bigint "sale_return_id", null: false
    t.bigint "item_id", null: false
    t.decimal "price", precision: 12, scale: 2, default: "0.0", null: false
    t.string "back_to_location"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["item_id"], name: "index_return_items_on_item_id"
    t.index ["sale_return_id"], name: "index_return_items_on_sale_return_id"
  end

  create_table "sale_items", force: :cascade do |t|
    t.bigint "sale_id", null: false
    t.bigint "item_id", null: false
    t.decimal "price", precision: 12, scale: 2, default: "0.0", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["item_id"], name: "index_sale_items_on_item_id"
    t.index ["sale_id"], name: "index_sale_items_on_sale_id"
  end

  create_table "sale_returns", force: :cascade do |t|
    t.string "number", null: false
    t.bigint "sale_id", null: false
    t.date "returned_on", null: false
    t.text "reason"
    t.decimal "refund_amount", precision: 12, scale: 2, default: "0.0", null: false
    t.string "refund_method", default: "cash", null: false
    t.bigint "user_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "store_id", null: false
    t.index ["sale_id"], name: "index_sale_returns_on_sale_id"
    t.index ["store_id", "number"], name: "index_sale_returns_on_store_id_and_number", unique: true
    t.index ["store_id"], name: "index_sale_returns_on_store_id"
    t.index ["user_id"], name: "index_sale_returns_on_user_id"
  end

  create_table "sales", force: :cascade do |t|
    t.string "number", null: false
    t.bigint "customer_id", null: false
    t.date "sold_on", null: false
    t.string "payment_method", default: "cash", null: false
    t.string "status", default: "unpaid", null: false
    t.decimal "total", precision: 12, scale: 2, default: "0.0", null: false
    t.text "notes"
    t.bigint "user_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.decimal "discount", precision: 12, scale: 2, default: "0.0", null: false
    t.bigint "store_id", null: false
    t.string "group_number"
    t.index ["customer_id"], name: "index_sales_on_customer_id"
    t.index ["store_id", "group_number"], name: "index_sales_on_store_id_and_group_number"
    t.index ["store_id", "number"], name: "index_sales_on_store_id_and_number", unique: true
    t.index ["store_id"], name: "index_sales_on_store_id"
    t.index ["user_id"], name: "index_sales_on_user_id"
  end

  create_table "sample_records", force: :cascade do |t|
    t.string "record_type", null: false
    t.bigint "record_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["record_type", "record_id"], name: "index_sample_records_on_record_type_and_record_id", unique: true
  end

  create_table "sessions", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "ip_address"
    t.string "user_agent"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_sessions_on_user_id"
  end

  create_table "stores", force: :cascade do |t|
    t.string "name", null: false
    t.string "name_ar"
    t.string "accent", default: "blue", null: false
    t.string "address"
    t.string "address_ar"
    t.string "phone"
    t.text "invoice_terms"
    t.text "invoice_terms_ar"
    t.string "invoice_prefix", default: "INV", null: false
    t.boolean "uses_shelf_map", default: false, null: false
    t.integer "position", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "cr_number"
    t.string "po_box"
    t.string "brand_color"
    t.integer "max_invoice_items", default: 5, null: false
  end

  create_table "users", force: :cascade do |t|
    t.string "email_address", null: false
    t.string "password_digest", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "name"
    t.string "role", default: "staff", null: false
    t.bigint "store_id"
    t.boolean "active", default: true, null: false
    t.index ["email_address"], name: "index_users_on_email_address", unique: true
    t.index ["store_id"], name: "index_users_on_store_id"
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "branches", "stores"
  add_foreign_key "code_series", "customers", column: "supplier_id"
  add_foreign_key "code_series", "stores"
  add_foreign_key "count_sheets", "stores"
  add_foreign_key "count_sheets", "users", column: "closed_by_id"
  add_foreign_key "count_sheets", "users", column: "owner_checked_by_id"
  add_foreign_key "expense_categories", "expense_categories", column: "parent_id"
  add_foreign_key "expenses", "stores"
  add_foreign_key "expenses", "users"
  add_foreign_key "holders", "branches"
  add_foreign_key "holders", "holders", column: "parent_id"
  add_foreign_key "item_costs", "items"
  add_foreign_key "item_costs", "users"
  add_foreign_key "items", "branches"
  add_foreign_key "items", "customers", column: "supplier_id"
  add_foreign_key "items", "holders"
  add_foreign_key "items", "purchases"
  add_foreign_key "items", "stores"
  add_foreign_key "location_counts", "count_sheets"
  add_foreign_key "location_counts", "users", column: "evening_by_id"
  add_foreign_key "location_counts", "users", column: "morning_by_id"
  add_foreign_key "movements", "items"
  add_foreign_key "movements", "sales"
  add_foreign_key "movements", "stores"
  add_foreign_key "movements", "users", column: "checked_by_id"
  add_foreign_key "movements", "users", column: "taken_by_id"
  add_foreign_key "payments", "expenses", column: "fee_expense_id", on_delete: :nullify
  add_foreign_key "payments", "sales"
  add_foreign_key "purchases", "customers", column: "supplier_id"
  add_foreign_key "purchases", "stores"
  add_foreign_key "purchases", "users"
  add_foreign_key "return_items", "items"
  add_foreign_key "return_items", "sale_returns"
  add_foreign_key "sale_items", "items"
  add_foreign_key "sale_items", "sales"
  add_foreign_key "sale_returns", "sales"
  add_foreign_key "sale_returns", "stores"
  add_foreign_key "sale_returns", "users"
  add_foreign_key "sales", "customers"
  add_foreign_key "sales", "stores"
  add_foreign_key "sales", "users"
  add_foreign_key "sessions", "users"
  add_foreign_key "users", "stores"
end
