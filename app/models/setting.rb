# Shop-wide settings (one row). The accent colour is picked per shop.
class Setting < ApplicationRecord
  ACCENTS = {
    "blue" => "#2563eb", "emerald" => "#059669", "gold" => "#a16207", "wine" => "#9f1239", "graphite" => "#3f3f46"
  }.freeze

  validates :accent, inclusion: { in: ACCENTS.keys }
  validates :shop_name, presence: true

  def self.current = first_or_create!
  def accent_hex = ACCENTS.fetch(accent)
end
