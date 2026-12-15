class Watch < ApplicationRecord
  STATUSES = %w[in_stock reserved sold].freeze
  CONDITIONS = [ "New", "Unworn", "Excellent", "Very good", "Good", "Fair" ].freeze

  belongs_to :supplier, class_name: "Customer", optional: true
  belongs_to :purchase, optional: true
  has_many :sale_items, dependent: :restrict_with_error
  has_many :sales, through: :sale_items
  has_many_attached :photos

  enum :status, STATUSES.index_by(&:itself), default: "in_stock"

  normalizes :serial_number, :reference_number, with: ->(v) { v.to_s.strip.presence }

  validates :code, presence: true, uniqueness: { case_sensitive: false }
  validates :brand, presence: true
  validates :serial_number, uniqueness: { case_sensitive: false }, allow_nil: true
  validates :cost_price, numericality: { greater_than_or_equal_to: 0 }
  validates :asking_price, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true

  before_validation :assign_code, on: :create

  scope :search, ->(q) {
    next all if q.blank?
    term = "%#{sanitize_sql_like(q.strip)}%"
    where("watches.code ILIKE :t OR watches.brand ILIKE :t OR watches.model ILIKE :t OR " \
          "watches.reference_number ILIKE :t OR watches.serial_number ILIKE :t", t: term)
  }

  def title
    [ brand, model ].compact_blank.join(" ")
  end

  def current_sale
    sales.order(created_at: :desc).first
  end

  private

  def assign_code
    self.code = format("W-%05d", Counter.next!("watch")) if code.blank?
  end
end
