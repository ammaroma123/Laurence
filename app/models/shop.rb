# Shared lists: item kinds, the LAURENCE shelf map (manual Ch. 3, used by
# stores with "uses shelf map" on), and status / movement codes.
# Code series live per store in the code_series table.
module Shop
  CATEGORIES = { "jewelry" => "Jewelry", "watch" => "Watch", "branded_jewelry" => "Branded jewelry" }.freeze

  SHOWCASE_LOCATIONS = ((1..8).map { |s| "#{s}B" } + (1..8).map { |s| "#{s}C" } + %w[M1-A M2-A O1 O2]).freeze
  STORAGE_LOCATIONS  = (%w[A D E F].flat_map { |l| (1..8).map { |s| "#{s}#{l}" } } + %w[M1-B M2-B]).freeze
  LOCATIONS = (SHOWCASE_LOCATIONS + STORAGE_LOCATIONS).freeze

  # Status codes printed on the stock cards.
  STATUS_CODES = { "in_stock" => "IN", "reserved" => "IN", "sold" => "S", "returned_to_supplier" => "RS", "out_for_repair" => "R" }.freeze

  MOVEMENT_REASONS = { "S" => "Sale", "R" => "Repair / sizing", "RS" => "Return to supplier", "M" => "Moved" }.freeze

  JEWELRY_TYPES = %w[Ring Necklace Pendant Bracelet Bangle Earrings Brooch Cufflinks Set Other].freeze
  DIAMOND_COLORS = %w[D E F G H I J K L M Fancy].freeze
  DIAMOND_CLARITIES = %w[FL IF VVS1 VVS2 VS1 VS2 SI1 SI2 I1 I2].freeze
  KARATS = %w[24K 22K 21K 18K 14K 9K Platinum Silver].freeze


  # "3B", "M1-A", "O1", or with a tray number: "3B-2", "M1-A-2"
  def self.valid_location?(address)
    return false if address.blank?
    LOCATIONS.include?(address) || LOCATIONS.any? { |l| address.match?(/\A#{Regexp.escape(l)}-\d+\z/) }
  end

  # Stores on the shelf map need a map address; others take any place name.
  def self.location_ok?(store, address)
    return false if address.blank?
    store&.uses_shelf_map ? valid_location?(address) : true
  end

  def self.showcase?(address)
    SHOWCASE_LOCATIONS.any? { |l| address == l || address.to_s.start_with?("#{l}-") }
  end
end
