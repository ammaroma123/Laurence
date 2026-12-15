class CustomerIdDocuments < ActiveRecord::Migration[8.1]
  def up
    add_column :customers, :id_type, :string
    add_column :customers, :id_expires_on, :date
    execute "UPDATE active_storage_attachments SET name = 'id_documents' WHERE record_type = 'Customer' AND name = 'id_photo'"
  end

  def down
    execute "UPDATE active_storage_attachments SET name = 'id_photo' WHERE record_type = 'Customer' AND name = 'id_documents'"
    remove_column :customers, :id_expires_on
    remove_column :customers, :id_type
  end
end
