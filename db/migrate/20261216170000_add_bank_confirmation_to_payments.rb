# A card payment waits for the bank: the sale stays open until the money
# arrives, then the amount received and the bank's cut are recorded.
# Card payments taken before this count as already received in full.
class AddBankConfirmationToPayments < ActiveRecord::Migration[8.1]
  def up
    add_column :payments, :bank_received_on, :date
    add_column :payments, :bank_amount, :decimal, precision: 12, scale: 2
    add_reference :payments, :fee_expense, foreign_key: { to_table: :expenses, on_delete: :nullify }
    execute "UPDATE payments SET bank_received_on = paid_on, bank_amount = amount WHERE method = 'card'"
  end

  def down
    execute "UPDATE sales SET status = 'paid' WHERE status = 'bank'"
    remove_reference :payments, :fee_expense
    remove_column :payments, :bank_amount
    remove_column :payments, :bank_received_on
  end
end
