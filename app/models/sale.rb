class Sale < ApplicationRecord
  include StoreScoped
  PAYMENT_METHODS = Purchase::PAYMENT_METHODS
  # "bank" = the customer paid by card and we are waiting for the bank to send the money.
  STATUSES = %w[unpaid partial bank paid cancelled].freeze

  belongs_to :customer
  belongs_to :user, optional: true
  has_many :sale_items, dependent: :destroy
  has_many :items, through: :sale_items
  has_many :payments, dependent: :destroy
  has_many :movements, dependent: :nullify
  has_many :sale_returns, dependent: :restrict_with_error

  enum :status, STATUSES.index_by(&:itself), default: "unpaid"

  validates :sold_on, presence: true
  validates :payment_method, inclusion: { in: PAYMENT_METHODS }
  validate :has_items

  before_validation :assign_defaults, on: :create

  # Other invoices made in the same sale (a sale bigger than one invoice holds is split).
  def sibling_sales = group_number.present? ? Sale.where(group_number: group_number).where.not(id: id).order(:id) : Sale.none
  def group_sales = group_number.present? ? Sale.where(group_number: group_number).order(:id).to_a : [ self ]

  def subtotal = sale_items.sum(&:price)
  def refunded = sale_returns.sum(:refund_amount)
  def returned_item_ids = ReturnItem.joins(:sale_return).where(sale_returns: { sale_id: id }).pluck(:item_id)
  def returnable_sale_items = sale_items.reject { |si| returned_item_ids.include?(si.item_id) }
  def amount_paid = payments.sum(:amount)
  def balance_due = total - amount_paid
  def bank_fees = payments.sum(&:bank_fee)

  def refresh_status!
    return if cancelled?
    paid = amount_paid
    full = paid >= total
    update!(status: full ? (payments.any?(&:waiting_for_bank?) ? "bank" : "paid") : (paid.positive? ? "partial" : "unpaid"))
    # Movement log: a sale line stays open until the sale is complete.
    movements.open.each { |m| m.close!(user: Current.session&.user) } if paid?
  end

  # Cancelling puts the items back where they came from; nothing is deleted.
  def cancel!(user: nil)
    return false if sale_returns.exists?
    transaction do
      movements.where(reason: "S").each do |m|
        m.update!(closed_on: Date.current, back_to_location: m.from_location, checked_by: user,
                  details: [ m.details, "Sale cancelled" ].compact_blank.join(" · "))
        m.item.update!(status: "in_stock", location: m.from_location)
      end
      items.where.not(id: movements.select(:item_id)).each { |i| i.update!(status: "in_stock") }
      update!(status: "cancelled")
    end
    true
  end

  private

  def assign_defaults
    self.sold_on ||= Date.current
    self.number = format("%s-%04d", store.invoice_prefix, Counter.next!("sale:#{store_id}")) if number.blank? && store
  end

  def has_items
    errors.add(:base, "Pick at least one item") if sale_items.empty?
  end
end
