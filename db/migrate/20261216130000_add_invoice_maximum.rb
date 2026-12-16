# A printed invoice holds a fixed number of pieces. A bigger sale is split into
# several invoices, tied together by the number of the first one.
class AddInvoiceMaximum < ActiveRecord::Migration[8.1]
  def change
    add_column :stores, :max_invoice_items, :integer, null: false, default: 5
    add_column :sales, :group_number, :string
    add_index :sales, [ :store_id, :group_number ]
  end
end
