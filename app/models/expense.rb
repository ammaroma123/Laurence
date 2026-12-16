class Expense < ApplicationRecord
  include StoreScoped
  CATEGORIES = [ "Rent", "Salaries", "Utilities", "Transportation", "Shipping", "Government fees", "Office supplies", "Marketing", "Fees", "Other" ].freeze
  METHODS = Purchase::PAYMENT_METHODS

  belongs_to :user, optional: true

  validates :spent_on, presence: true
  validates :category, presence: true
  validates :amount, numericality: { greater_than: 0 }
  validates :paid_by, inclusion: { in: METHODS }
end
