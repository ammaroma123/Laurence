# Expense categories become a list people can add to, each with sub-categories
# (Rent: House rent, Villa rent, Shop rent). Expenses keep the names as text.
class CreateExpenseCategories < ActiveRecord::Migration[8.1]
  START = [ "Rent", "Salaries", "Utilities", "Transportation", "Shipping", "Government fees", "Office supplies", "Marketing", "Fees", "Other" ].freeze
  RENT = [ "House rent", "Villa rent", "Shop rent" ].freeze

  def up
    create_table :expense_categories do |t|
      t.string :name, null: false
      t.references :parent, foreign_key: { to_table: :expense_categories }
      t.integer :position, null: false, default: 0
      t.timestamps
    end
    add_column :expenses, :subcategory, :string

    now = Time.current
    names = START | select_values("SELECT DISTINCT category FROM expenses WHERE category IS NOT NULL AND category <> ''")
    names.each_with_index do |name, i|
      execute "INSERT INTO expense_categories (name, position, created_at, updated_at) VALUES (#{quote(name)}, #{i}, #{quote(now)}, #{quote(now)})"
    end
    rent = select_value("SELECT id FROM expense_categories WHERE name = 'Rent' AND parent_id IS NULL")
    RENT.each_with_index do |name, i|
      execute "INSERT INTO expense_categories (name, parent_id, position, created_at, updated_at) VALUES (#{quote(name)}, #{rent}, #{i}, #{quote(now)}, #{quote(now)})"
    end
  end

  def down
    remove_column :expenses, :subcategory
    drop_table :expense_categories
  end
end
