class Expense < ApplicationRecord
  include StoreScoped
  METHODS = Purchase::PAYMENT_METHODS

  belongs_to :user, optional: true

  validates :spent_on, presence: true
  validates :category, presence: true
  normalizes :subcategory, with: ->(s) { s.to_s.squish.presence }

  def category_label = [ category, subcategory ].compact_blank.join(" · ")
  validates :amount, numericality: { greater_than: 0 }
  validates :paid_by, inclusion: { in: METHODS }
end
