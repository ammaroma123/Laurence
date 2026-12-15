class SaleItem < ApplicationRecord
  belongs_to :sale
  belongs_to :item

  validates :price, numericality: { greater_than_or_equal_to: 0 }
  validate :item_available, on: :create

  private

  def item_available
    errors.add(:base, "#{item.code} is already sold") if item&.sold?
  end
end
