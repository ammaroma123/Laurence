class Payment < ApplicationRecord
  belongs_to :sale
  validates :amount, numericality: { greater_than: 0 }
  validates :method, inclusion: { in: Purchase::PAYMENT_METHODS }
  before_validation { self.paid_on ||= Date.current }
  after_commit { sale.refresh_status! }
end
