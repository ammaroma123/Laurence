class Item < ApplicationRecord
  include StoreScoped
  STATUSES = %w[in_stock reserved out_for_repair returned_to_supplier sold].freeze
  AVAILABLE = %w[in_stock reserved].freeze
  CONDITIONS = [ "New", "Unworn", "Excellent", "Very good", "Good", "Fair" ].freeze

  belongs_to :supplier, class_name: "Customer", optional: true
  belongs_to :purchase, optional: true
  belongs_to :branch
  belongs_to :holder, optional: true
  has_many :sale_items, dependent: :restrict_with_error
  has_many :sales, through: :sale_items
  has_many :movements, dependent: :restrict_with_error
  has_many :item_costs, -> { order(:spent_on, :id) }, dependent: :destroy
  has_many_attached :photos

  enum :status, STATUSES.index_by(&:itself), default: "in_stock"

  normalizes :serial_number, :reference_number, :receipt_number, with: ->(v) { v.to_s.strip.presence }
  normalizes :location, with: ->(v) { v.to_s.strip.upcase.presence }

  validate :series_belongs_to_store, on: :create
  validate :holder_in_branch
  validates :code, presence: true, on: :update
  validates :code, uniqueness: { case_sensitive: false }, allow_nil: true
  validates :category, inclusion: { in: Shop::CATEGORIES.keys }
  validates :brand, presence: true, unless: :jewelry?
  validates :jewelry_type, presence: true, if: :jewelry?
  validates :serial_number, uniqueness: { case_sensitive: false }, allow_nil: true
  validates :cost_price, numericality: { greater_than_or_equal_to: 0 }
  validates :asking_price, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true
  validates :weight_grams, numericality: { greater_than: 0 }, allow_nil: true
  validate :location_on_shop_map

  # On the stock-in form a jewelry piece's supplier reference has its own box
  # (the watch reference box is hidden for jewelry); both land in reference_number.
  def supplier_ref=(value)
    self.reference_number = value.to_s.strip.upcase if value.present?
  end

  normalizes :diamond_clarity, :diamond_color, with: ->(v) { v.to_s.strip.upcase.presence }
  validates :diamond_carat, numericality: { greater_than: 0 }, allow_nil: true
  before_validation { self.cost_price = 0 if cost_price.blank? }
  before_validation :apply_series, on: :create
  before_create :assign_code

  scope :available, -> { where(status: AVAILABLE) }
  # Ammar's order: available in the home city, then available elsewhere, then
  # out for repair / returned, then sold. Newest first inside each group.
  scope :by_priority, -> {
    home = "(SELECT b.id FROM branches b WHERE b.store_id = items.store_id ORDER BY b.position, b.id LIMIT 1)"
    order(Arel.sql(<<~SQL.squish), created_at: :desc)
      CASE WHEN items.status IN ('in_stock', 'reserved') AND items.branch_id = #{home} THEN 0
           WHEN items.status IN ('in_stock', 'reserved') THEN 1
           WHEN items.status = 'sold' THEN 3 ELSE 2 END
    SQL
  }
  scope :search, ->(q) {
    next all if q.blank?
    term = "%#{sanitize_sql_like(q.strip)}%"
    where("items.code ILIKE :t OR items.brand ILIKE :t OR items.model ILIKE :t OR items.jewelry_type ILIKE :t OR " \
          "items.reference_number ILIKE :t OR items.serial_number ILIKE :t OR items.location ILIKE :t", t: term)
  }

  def jewelry? = category == "jewelry"
  def watch? = category == "watch"
  def consignment? = ownership == "consignment"
  def status_code = Shop::STATUS_CODES[status]
  def category_name = Shop::CATEGORIES[category]
  def code_series = CodeSeries.find_by(code: series)

  # "1.00 ct · G · VS1"
  def diamond_summary
    [ (diamond_carat && "#{format('%.2f', diamond_carat)} ct"), diamond_color, diamond_clarity ].compact_blank.join(" · ")
  end
  def series_name = code_series&.name
  def open_movement = movements.where(closed_on: nil).order(:created_at).last

  def title
    if jewelry?
      [ karat, jewelry_type, (brand if brand.present?) ].compact_blank.join(" ")
    else
      [ brand, model ].compact_blank.join(" ")
    end
  end

  # Where the piece is: city, who holds it, and the shelf spot if any.
  def whereabouts = [ (holder ? holder.chain : branch&.name), location ].compact_blank.join(" · ")

  # Purchase cost plus extra costs added later (transport, service...).
  # Value of a set of pieces per city or holder: what they cost (with extra costs), or their selling prices.
  def self.worth_by(scope, column, at_cost:)
    return scope.group(column).sum(:asking_price).transform_values(&:to_d) unless at_cost
    cost = scope.group(column).sum(:cost_price)
    extra = ItemCost.joins(:item).where(item_id: scope.select(:id)).group("items.#{column}").sum(:amount)
    (cost.keys | extra.keys).index_with { |k| cost[k].to_d + extra[k].to_d }
  end

  def extra_costs = item_costs.sum(&:amount)
  def total_cost = cost_price.to_d + extra_costs
  def outside_home? = branch_id.present? && store && branch_id != store.default_branch&.id
  def sold_before? = !sold? && sale_items.any?

  def value_in_qar = branch.to_qar(asking_price || 0)
  def cost_in_qar = branch.to_qar(cost_price || 0)

  def current_sale
    sales.where.not(status: "cancelled").order(created_at: :desc).first
  end

  # Moves an item and records it in the movement log (Ch. 3: every item that
  # leaves its home gets a line; M = moved is closed at once).
  def move_to!(new_location, user:)
    transaction do
      movements.create!(reason: "M", from_location: location, to_location: new_location, taken_by: user,
                        taken_on: Date.current, closed_on: Date.current, back_to_location: new_location, checked_by: user)
      update!(location: new_location)
    end
  end

  private

  def apply_series
    self.branch ||= store&.default_branch
    info = store&.code_series&.find_by(code: series)
    return unless info
    self.category = info.category
    self.ownership = info.ownership
    self.supplier = info.supplier if info.supplier
  end

  def holder_in_branch
    errors.add(:holder, "must be someone in #{branch&.name}") if holder && holder.branch_id != branch_id
  end

  def series_belongs_to_store
    errors.add(:series, "must be one of this store's code series") unless store&.code_series&.exists?(code: series)
  end

  # Runs inside the save transaction, so a failed save never uses up a code.
  def assign_code
    return if code.present?
    self.series_number = Counter.next!("series:#{series}")
    self.code = format("%s-%04d", series, series_number)
  end

  def location_on_shop_map
    return if location.blank? || Shop.location_ok?(store, location)
    errors.add(:location, "#{location} is not on the shop map (e.g. 3B, M1-A, O1, or 3B-2 for a tray)")
  end
end
