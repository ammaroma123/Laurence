# "Supplies" is now called "Office supplies"; expenses already saved follow the new name.
class RenameSuppliesExpenses < ActiveRecord::Migration[8.1]
  def up = execute("UPDATE expenses SET category = 'Office supplies' WHERE category = 'Supplies'")
  def down = execute("UPDATE expenses SET category = 'Supplies' WHERE category = 'Office supplies'")
end
