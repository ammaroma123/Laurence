class Sale < ApplicationRecord
  PAYMENT_METHODS = Purchase::PAYMENT_METHODS
  STATUSES = %w[unpaid partial paid cancelled].freeze

  belongs_to :customer
  belongs_to :user, optional: true
  has_many :sale_items, dependent: :destroy
  has_many :items, through: :sale_items
  has_many :payments, dependent: :destroy
  has_many :movements, dependent: :nullify

  enum :status, STATUSES.index_by(&:itself), default: "unpaid"

  validates :sold_on, presence: true
  validates :payment_method, inclusion: { in: PAYMENT_METHODS }
  validate :has_items

  before_validation :assign_defaults, on: :create

  def amount_paid = payments.sum(:amount)
  def balance_due = total - amount_paid

  def refresh_status!
    return if cancelled?
    paid = amount_paid
    update!(status: paid >= total ? "paid" : (paid.positive? ? "partial" : "unpaid"))
    # Movement log: a sale line stays open until the sale is complete.
    movements.open.each { |m| m.close!(user: Current.session&.user) } if paid?
  end

  # Cancelling puts the items back where they came from; nothing is deleted.
  def cancel!(user: nil)
    transaction do
      movements.where(reason: "S").each do |m|
        m.update!(closed_on: Date.current, back_to_location: m.from_location, checked_by: user,
                  details: [ m.details, "Sale cancelled" ].compact_blank.join(" · "))
        m.item.update!(status: "in_stock", location: m.from_location)
      end
      items.where.not(id: movements.select(:item_id)).each { |i| i.update!(status: "in_stock") }
      update!(status: "cancelled")
    end
  end

  private

  def assign_defaults
    self.sold_on ||= Date.current
    self.number = format("INV-%04d", Counter.next!("sale")) if number.blank?
  end

  def has_items
    errors.add(:base, "Pick at least one item") if sale_items.empty?
  end
end
