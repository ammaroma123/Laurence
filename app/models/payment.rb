class Payment < ApplicationRecord
  FEE_CATEGORY = "Fees".freeze
  FEE_SUBCATEGORY = "Bank card fee".freeze

  belongs_to :sale
  belongs_to :fee_expense, class_name: "Expense", optional: true
  validates :amount, numericality: { greater_than: 0 }
  validates :method, inclusion: { in: Purchase::PAYMENT_METHODS }
  before_validation { self.paid_on ||= Date.current }
  after_commit { sale.refresh_status! }

  scope :waiting_for_bank, -> { where(method: "card", bank_received_on: nil) }

  # Card money reaches the bank later, often less the bank's cut.
  def waiting_for_bank? = method == "card" && bank_received_on.nil?
  def bank_fee = bank_amount ? amount - bank_amount : 0

  # The money arrived. What the bank kept is saved as an expense, so profit after expenses is right.
  def confirm_bank!(received:, on: Date.current, user: nil)
    received = received.to_d
    raise ArgumentError, "Enter the amount the bank paid" unless received.positive?
    raise ArgumentError, "The bank can't pay more than the customer paid (#{amount.to_fs(:delimited)} QAR)" if received > amount
    transaction do
      fee = amount - received
      expense = nil
      if fee.positive?
        parent = ExpenseCategory.top.where("LOWER(name) = ?", FEE_CATEGORY.downcase).first || ExpenseCategory.create!(name: FEE_CATEGORY)
        parent.subcategories.find_by("LOWER(name) = ?", FEE_SUBCATEGORY.downcase) || parent.subcategories.create!(name: FEE_SUBCATEGORY)
        expense = Expense.create!(store: sale.store, spent_on: on, category: parent.name, subcategory: FEE_SUBCATEGORY, amount: fee, paid_by: "card",
                                  description: "Bank kept this from the card payment on #{sale.number}", user: user)
      end
      update!(bank_received_on: on, bank_amount: received, fee_expense: expense)
    end
  end

  # Undo a bank confirmation (wrong amount typed); the fee expense it made goes with it.
  def reopen_bank!
    return unless method == "card" && bank_received_on
    transaction do
      expense = fee_expense
      update!(bank_received_on: nil, bank_amount: nil, fee_expense: nil)
      expense&.destroy!
    end
  end
end
