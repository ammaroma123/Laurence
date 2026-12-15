class ItemCost < ApplicationRecord
  SUGGESTIONS = [ "Transport", "Shipping", "Customs", "Service", "Polishing", "Repair", "Strap", "Commission", "Insurance" ].freeze

  belongs_to :item
  belongs_to :user, optional: true

  validates :description, presence: true
  validates :amount, numericality: { greater_than: 0 }
  validates :spent_on, presence: true
end
