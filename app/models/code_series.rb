# An item code series such as LJ-W-SR: what kind of piece it is, whether it is
# ours, on consignment or from a supplier. Codes run in order and are never reused.
class CodeSeries < ApplicationRecord
  self.table_name = "code_series"
  OWNERSHIPS = { "own" => "Our own stock", "consignment" => "Consignment", "supplier" => "From a supplier" }.freeze

  belongs_to :store
  belongs_to :supplier, class_name: "Customer", optional: true

  normalizes :code, with: ->(c) { c.to_s.strip.upcase }

  validates :code, presence: true, uniqueness: true, format: { with: /\A[A-Z0-9]+(-[A-Z0-9]+)*\z/, message: "use capital letters, numbers and dashes, like LJ-W-SR" }
  validates :name, presence: true
  validates :category, inclusion: { in: Shop::CATEGORIES.keys }
  validates :ownership, inclusion: { in: OWNERSHIPS.keys }
  validates :supplier, presence: { message: "must be picked for a supplier series" }, if: -> { ownership == "supplier" }

  def label = "#{code} · #{name}"
  def used? = Item.all_stores.exists?(series: code)
end
