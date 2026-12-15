class Sale < ApplicationRecord
  PAYMENT_METHODS = Purchase::PAYMENT_METHODS
  STATUSES = %w[unpaid partial paid cancelled].freeze

  belongs_to :customer
  belongs_to :user, optional: true
  has_many :sale_items, dependent: :destroy
  has_many :watches, through: :sale_items
  has_many :payments, dependent: :destroy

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
  end

  # Cancelling puts the watches back in stock; nothing is deleted.
  def cancel!
    transaction do
      watches.each { |w| w.update!(status: "in_stock") }
      update!(status: "cancelled")
    end
  end

  private

  def assign_defaults
    self.sold_on ||= Date.current
    self.number = format("INV-%04d", Counter.next!("sale")) if number.blank?
  end

  def has_items
    errors.add(:base, "Pick at least one watch") if sale_items.empty?
  end
end
