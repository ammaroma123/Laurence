class Purchase < ApplicationRecord
  include StoreScoped
  PAYMENT_METHODS = %w[cash card bank_transfer cheque other].freeze

  belongs_to :supplier, class_name: "Customer"
  belongs_to :user, optional: true
  has_many :items, dependent: :restrict_with_error

  # The code series and consignment receipt apply to every item on this stock-in.
  attr_accessor :series, :receipt_number, :branch, :holder

  accepts_nested_attributes_for :items, reject_if: ->(a) { a.slice(:brand, :model, :jewelry_type).values.all?(&:blank?) }

  validates :purchased_on, presence: true
  validates :payment_method, inclusion: { in: PAYMENT_METHODS }
  validate :has_items
  validate(on: :create) { errors.add(:series, "must be picked") unless store&.code_series&.exists?(code: series) }

  before_validation :assign_defaults, on: :create
  before_save :sync_items_and_total

  private

  def assign_defaults
    items.each do |i|
      i.store = store
      i.branch = branch if branch
      i.holder = holder if holder
      i.series = series
      i.receipt_number ||= receipt_number
    end
    self.purchased_on ||= Date.current
    self.number = format("P-%04d", Counter.next!("purchase:#{store_id}")) if number.blank?
  end

  def sync_items_and_total
    items.each { |w| w.supplier = supplier }
    self.total = items.sum { |w| w.cost_price.to_d }
  end

  def has_items
    errors.add(:base, "Add at least one item") if items.reject(&:marked_for_destruction?).empty?
  end
end
