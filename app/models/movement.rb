# One line of the Movement Log (manual Ch. 3).
class Movement < ApplicationRecord
  include StoreScoped
  before_validation { self.store_id ||= item&.store_id }
  belongs_to :item
  belongs_to :sale, optional: true
  belongs_to :taken_by, class_name: "User", optional: true
  belongs_to :checked_by, class_name: "User", optional: true

  validates :reason, inclusion: { in: Shop::MOVEMENT_REASONS.keys }
  validates :taken_on, presence: true

  scope :open, -> { where(closed_on: nil) }
  scope :recent, -> { order(taken_on: :desc, created_at: :desc) }

  def open? = closed_on.nil?
  def reason_name = Shop::MOVEMENT_REASONS[reason]

  def close!(user:, back_to: nil)
    update!(closed_on: Date.current, checked_by: user, back_to_location: back_to)
  end
end
