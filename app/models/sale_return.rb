# A customer brings back one or more items from a sale. Items go back to a shop location,
# the movement log records it, and the refund is written down. Nothing is deleted.
class SaleReturn < ApplicationRecord
  include StoreScoped
  REFUND_METHODS = Purchase::PAYMENT_METHODS

  belongs_to :sale
  belongs_to :user, optional: true
  has_many :return_items, dependent: :destroy
  has_many :items, through: :return_items

  validates :returned_on, presence: true
  validates :refund_method, inclusion: { in: REFUND_METHODS }
  validates :refund_amount, numericality: { greater_than_or_equal_to: 0 }
  validate :has_items

  before_validation :assign_defaults, on: :create
  after_create :put_items_back

  private

  def assign_defaults
    self.returned_on ||= Date.current
    self.number = format("RET-%04d", Counter.next!("return:#{store_id}")) if number.blank?
  end

  def has_items
    errors.add(:base, "Pick at least one item to return") if return_items.empty?
    return_items.each do |ri|
      errors.add(:base, "Choose where #{ri.item&.code} goes back to") unless Shop.location_ok?(store, ri.back_to_location)
    end
  end

  def put_items_back
    return_items.each do |ri|
      item = ri.item
      item.movements.where(sale: sale, reason: "S").open.each { |m| m.close!(user: user, back_to: ri.back_to_location) }
      item.movements.create!(reason: "M", sale: sale, to_location: ri.back_to_location, taken_by: user, taken_on: returned_on,
                             closed_on: returned_on, back_to_location: ri.back_to_location,
                             details: "Returned by customer · #{number} · #{sale.number}")
      item.update!(status: "in_stock", location: ri.back_to_location)
    end
  end
end
