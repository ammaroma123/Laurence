# Someone holding our stock in a branch city, e.g. Naji in Dubai. A holder can
# pass pieces on to others (Naji -> Ali), so holders form a tree; each level's
# worth includes everything held further down.
class Holder < ApplicationRecord
  belongs_to :branch
  belongs_to :parent, class_name: "Holder", optional: true
  has_many :children, -> { order(:name) }, class_name: "Holder", foreign_key: :parent_id, dependent: :restrict_with_error, inverse_of: :parent
  has_many :items, dependent: :restrict_with_error

  validates :name, presence: true
  validate :parent_in_same_branch

  before_validation { self.branch ||= parent&.branch }

  scope :top, -> { where(parent_id: nil) }

  def descendant_ids
    ids = [ id ]
    frontier = [ id ]
    while frontier.any?
      frontier = Holder.where(parent_id: frontier).pluck(:id) - ids
      ids.concat(frontier)
    end
    ids
  end

  # Pieces held by this person and everyone under them.
  def all_items = Item.where(holder_id: descendant_ids)

  def path = (parent ? parent.path + [ self ] : [ self ])
  def chain = ([ branch.name ] + path.map(&:name)).join(" · ")

  private

  def parent_in_same_branch
    return unless parent
    errors.add(:parent, "must be in the same city") if parent.branch_id != branch_id
    errors.add(:parent, "can't be this person or someone under them") if persisted? && descendant_ids.include?(parent_id)
  end
end
