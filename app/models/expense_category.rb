# The list of expense categories and their sub-categories, shared by every shop.
# An expense stores the names as text, so removing one never changes old expenses.
class ExpenseCategory < ApplicationRecord
  belongs_to :parent, class_name: "ExpenseCategory", optional: true
  has_many :subcategories, -> { order(:position, :name) }, class_name: "ExpenseCategory", foreign_key: :parent_id, dependent: :destroy, inverse_of: :parent

  normalizes :name, with: ->(n) { n.to_s.squish }
  validates :name, presence: true, length: { maximum: 60 }
  validate :name_not_taken
  before_create { self.position = (self.class.where(parent_id: parent_id).maximum(:position) || -1) + 1 }

  scope :top, -> { where(parent_id: nil).order(:position, :name) }

  # { "Rent" => ["House rent", "Villa rent"], ... } in list order.
  def self.tree = top.includes(:subcategories).to_h { |c| [ c.name, c.subcategories.map(&:name) ] }

  private

  def name_not_taken
    taken = self.class.where(parent_id: parent_id).where("LOWER(name) = ?", name.to_s.downcase).where.not(id: id).exists?
    errors.add(:name, "is already in the list") if taken
  end
end
