# Ammar calls it "Bank charge".
class RenameBankCardFee < ActiveRecord::Migration[8.1]
  def up
    execute "UPDATE expenses SET subcategory = 'Bank charge', description = REPLACE(description, 'Bank kept this from the card payment on', 'Bank charge on the card payment for') WHERE subcategory = 'Bank card fee'"
    execute "UPDATE expense_categories SET name = 'Bank charge' WHERE name = 'Bank card fee' AND parent_id IS NOT NULL"
  end

  def down
    execute "UPDATE expenses SET subcategory = 'Bank card fee' WHERE subcategory = 'Bank charge'"
    execute "UPDATE expense_categories SET name = 'Bank card fee' WHERE name = 'Bank charge' AND parent_id IS NOT NULL"
  end
end
