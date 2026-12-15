class AddInvoiceBrandingToStores < ActiveRecord::Migration[8.1]
  def up
    add_column :stores, :cr_number, :string
    add_column :stores, :po_box, :string
    add_column :stores, :brand_color, :string
    Store.reset_column_information

    # Laurence's details from Ammar's letterhead (only where still blank).
    store = Store.where("name ILIKE ?", "Laurence%").order(:id).first or return
    store.name = "Laurence Jewelry"
    store.name_ar = "لاورنس جولري"
    store.address = "Sheraton Grand Doha Hotel Lobby" if store.address.blank?
    store.phone = "5020 0011" if store.phone.blank?
    store.cr_number = "197132"
    store.po_box = "6000 Doha, Qatar"
    store.brand_color = "#0f3624"
    store.save!(validate: false)
    logo = Rails.root.join("db/brand/laurence-emblem.png")
    store.logo.attach(io: File.open(logo), filename: "laurence-emblem.png", content_type: "image/png") unless store.logo.attached?
  end

  def down
    remove_column :stores, :cr_number
    remove_column :stores, :po_box
    remove_column :stores, :brand_color
  end
end
