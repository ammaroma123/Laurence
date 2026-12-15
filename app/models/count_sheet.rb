# Daily Count Sheet (manual form 2): morning and evening count per location.
class CountSheet < ApplicationRecord
  include StoreScoped
  has_many :location_counts, -> { order(:id) }, dependent: :destroy
  belongs_to :closed_by, class_name: "User", optional: true
  belongs_to :owner_checked_by, class_name: "User", optional: true

  validates :counted_on, presence: true, uniqueness: { scope: :store_id }

  def self.start!(date = Date.current)
    find_or_create_by!(counted_on: date) do |sheet|
      Shop::LOCATIONS.each { |loc| sheet.location_counts.build(location: loc) }
    end.tap(&:refresh_expected!)
  end

  def closed? = closed_at.present?

  # Expected pieces follow the system while the sheet is open.
  def refresh_expected!
    return if closed?
    counts = Item.available.where.not(location: nil).pluck(:location).tally
    location_counts.each do |lc|
      expected = counts.sum { |loc, n| loc == lc.location || loc.start_with?("#{lc.location}-") ? n : 0 }
      lc.update_column(:expected, expected) if lc.expected != expected
    end
  end

  def problems
    location_counts.filter_map do |lc|
      if lc.evening_count.nil?
        "#{lc.location}: evening count missing"
      elsif lc.difference? && lc.note.blank?
        "#{lc.location}: expected #{lc.expected}, counted #{[ lc.morning_count, lc.evening_count ].compact.join(' / ')}. Recount, check the movement log and sales, and write what happened"
      end
    end
  end

  def all_match? = location_counts.none?(&:difference?)

  def close!(user)
    return false if problems.any?
    update!(closed_at: Time.current, closed_by: user)
  end
end
