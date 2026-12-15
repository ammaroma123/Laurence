class Purchase < ApplicationRecord
  PAYMENT_METHODS = %w[cash card bank_transfer cheque other].freeze

  belongs_to :supplier, class_name: "Customer"
  belongs_to :user, optional: true
  has_many :watches, dependent: :restrict_with_error

  accepts_nested_attributes_for :watches, reject_if: ->(a) { a[:brand].blank? }

  validates :purchased_on, presence: true
  validates :payment_method, inclusion: { in: PAYMENT_METHODS }
  validate :has_watches

  before_validation :assign_defaults, on: :create
  before_save :sync_watches_and_total

  private

  def assign_defaults
    self.purchased_on ||= Date.current
    self.number = format("P-%04d", Counter.next!("purchase")) if number.blank?
  end

  def sync_watches_and_total
    watches.each { |w| w.supplier = supplier }
    self.total = watches.sum { |w| w.cost_price.to_d }
  end

  def has_watches
    errors.add(:base, "Add at least one watch") if watches.reject(&:marked_for_destruction?).empty?
  end
end
