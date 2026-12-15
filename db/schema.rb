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

ActiveRecord::Schema[8.1].define(version: 2026_12_15_173136) do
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
    t.index ["name"], name: "index_customers_on_name"
    t.index ["phone"], name: "index_customers_on_phone"
  end

  create_table "payments", force: :cascade do |t|
    t.bigint "sale_id", null: false
    t.decimal "amount", precision: 12, scale: 2, null: false
    t.string "method", default: "cash", null: false
    t.date "paid_on", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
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
    t.index ["number"], name: "index_purchases_on_number", unique: true
    t.index ["supplier_id"], name: "index_purchases_on_supplier_id"
    t.index ["user_id"], name: "index_purchases_on_user_id"
  end

  create_table "sale_items", force: :cascade do |t|
    t.bigint "sale_id", null: false
    t.bigint "watch_id", null: false
    t.decimal "price", precision: 12, scale: 2, default: "0.0", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["sale_id"], name: "index_sale_items_on_sale_id"
    t.index ["watch_id"], name: "index_sale_items_on_watch_id"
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
    t.index ["customer_id"], name: "index_sales_on_customer_id"
    t.index ["number"], name: "index_sales_on_number", unique: true
    t.index ["user_id"], name: "index_sales_on_user_id"
  end

  create_table "sessions", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "ip_address"
    t.string "user_agent"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_sessions_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "email_address", null: false
    t.string "password_digest", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "name"
    t.string "role", default: "staff", null: false
    t.index ["email_address"], name: "index_users_on_email_address", unique: true
  end

  create_table "watches", force: :cascade do |t|
    t.string "code", null: false
    t.string "brand", null: false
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
    t.index ["brand"], name: "index_watches_on_brand"
    t.index ["code"], name: "index_watches_on_code", unique: true
    t.index ["purchase_id"], name: "index_watches_on_purchase_id"
    t.index ["serial_number"], name: "index_watches_on_serial_number", unique: true, where: "((serial_number IS NOT NULL) AND ((serial_number)::text <> ''::text))"
    t.index ["status"], name: "index_watches_on_status"
    t.index ["supplier_id"], name: "index_watches_on_supplier_id"
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "payments", "sales"
  add_foreign_key "purchases", "customers", column: "supplier_id"
  add_foreign_key "purchases", "users"
  add_foreign_key "sale_items", "sales"
  add_foreign_key "sale_items", "watches"
  add_foreign_key "sales", "customers"
  add_foreign_key "sales", "users"
  add_foreign_key "sessions", "users"
  add_foreign_key "watches", "customers", column: "supplier_id"
  add_foreign_key "watches", "purchases"
end
