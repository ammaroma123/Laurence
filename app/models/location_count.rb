class LocationCount < ApplicationRecord
  belongs_to :count_sheet
  belongs_to :morning_by, class_name: "User", optional: true
  belongs_to :evening_by, class_name: "User", optional: true

  validates :morning_count, :evening_count, numericality: { only_integer: true, greater_than_or_equal_to: 0 }, allow_nil: true

  def showcase? = Shop.showcase?(location)

  def difference?
    [ morning_count, evening_count ].compact.any? { |c| c != expected }
  end
end
