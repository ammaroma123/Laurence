class SaleItem < ApplicationRecord
  belongs_to :sale
  belongs_to :watch

  validates :price, numericality: { greater_than_or_equal_to: 0 }
  validate :watch_available, on: :create

  private

  def watch_available
    errors.add(:base, "#{watch.code} is already sold") if watch&.sold?
  end
end
