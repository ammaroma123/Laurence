# One of Ammar's shops. Each has its own look, invoice details, code series and
# branches (the cities where its stock sits).
class Store < ApplicationRecord
  ACCENTS = {
    "blue" => "#2563eb", "emerald" => "#059669", "gold" => "#a16207", "wine" => "#9f1239", "graphite" => "#3f3f46"
  }.freeze

  has_many :branches, -> { order(:position, :id) }, dependent: :restrict_with_error, inverse_of: :store
  has_many :code_series, -> { order(:position, :id) }, class_name: "CodeSeries", dependent: :restrict_with_error, inverse_of: :store
  has_many :users, dependent: :nullify

  accepts_nested_attributes_for :branches, allow_destroy: true, reject_if: ->(a) { a[:name].blank? }

  validates :name, presence: true
  validates :accent, inclusion: { in: ACCENTS.keys }
  normalizes :invoice_prefix, with: ->(p) { p.to_s.strip.upcase }
  validates :invoice_prefix, presence: true, uniqueness: true, format: { with: /\A[A-Z0-9-]+\z/, message: "use capital letters, numbers and dashes" }

  after_create { branches.create!(name: name, currency: "QAR") if branches.none? }

  scope :ordered, -> { order(:position, :id) }

  LAURENCE_SERIES = [
    [ "LJ-J", "Shop jewelry", "jewelry", "own", nil ], [ "LJ-CJ", "Consignment jewelry", "jewelry", "consignment", nil ],
    [ "LJ-CBJ", "Consignment branded jewelry", "branded_jewelry", "consignment", nil ],
    [ "LJ-J-SR", "Jewelry from Samer Rajeh", "jewelry", "supplier", "Samer Rajeh" ], [ "LJ-W-SR", "Watches from Samer Rajeh", "watch", "supplier", "Samer Rajeh" ],
    [ "LJ-BJ-SR", "Branded jewelry from Samer Rajeh", "branded_jewelry", "supplier", "Samer Rajeh" ], [ "LJ-J-DAV", "Jewelry from Davio", "jewelry", "supplier", "Davio" ]
  ].freeze

  # The first store on a fresh install: LAURENCE with its manual's code series.
  def self.seed_laurence!
    find_by(name: "Laurence") || transaction do
      store = create!(name: "Laurence", uses_shelf_map: true, invoice_prefix: "INV")
      store.default_branch.update!(name: "Sheraton Grand Doha")
      LAURENCE_SERIES.each_with_index do |(code, name, category, ownership, supplier), i|
        sup = supplier && Customer.find_or_create_by!(name: supplier) { |c| c.supplier_code = supplier.split.map(&:first).join.upcase }
        store.code_series.create!(code: code, name: name, category: category, ownership: ownership, supplier: sup, position: i)
      end
      store
    end
  end

  def accent_hex = ACCENTS.fetch(accent)
  def multi_branch? = branches.size > 1
  def default_branch = branches.first
  def suppliers = Customer.where(id: code_series.where.not(supplier_id: nil).select(:supplier_id))
end
