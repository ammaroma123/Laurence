# Four kinds of login. Everyone who was "owner" until now becomes the main admin.
class AddLoginRoles < ActiveRecord::Migration[8.1]
  def up
    add_column :users, :active, :boolean, null: false, default: true
    execute "UPDATE users SET role = 'admin', store_id = NULL WHERE role = 'owner'"
  end

  def down
    execute "UPDATE users SET role = 'owner' WHERE role = 'admin'"
    execute "UPDATE users SET role = 'staff' WHERE role = 'accountant'"
    remove_column :users, :active
  end
end
