class ReturnItem < ApplicationRecord
  belongs_to :sale_return
  belongs_to :item

  validates :price, numericality: { greater_than_or_equal_to: 0 }
end
