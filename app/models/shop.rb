# Everything that comes from the LAURENCE shop manual: item code series
# (Ch. 2), shop locations (Ch. 3) and status / movement codes.
module Shop
  # code => what it is. supplier_code links the series to a supplier.
  SERIES = {
    "LJ-J"     => { name: "Shop jewelry",                    category: "jewelry",         ownership: "own" },
    "LJ-CJ"    => { name: "Consignment jewelry",             category: "jewelry",         ownership: "consignment" },
    "LJ-CBJ"   => { name: "Consignment branded jewelry",     category: "branded_jewelry", ownership: "consignment" },
    "LJ-J-SR"  => { name: "Jewelry from Samer Rajeh",        category: "jewelry",         ownership: "supplier", supplier_code: "SR" },
    "LJ-W-SR"  => { name: "Watches from Samer Rajeh",        category: "watch",           ownership: "supplier", supplier_code: "SR" },
    "LJ-BJ-SR" => { name: "Branded jewelry from Samer Rajeh", category: "branded_jewelry", ownership: "supplier", supplier_code: "SR" },
    "LJ-J-DAV" => { name: "Jewelry from Davio",              category: "jewelry",         ownership: "supplier", supplier_code: "DAV" }
  }.freeze

  SUPPLIERS = { "SR" => "Samer Rajeh", "DAV" => "Davio" }.freeze

  CATEGORIES = { "jewelry" => "Jewelry", "watch" => "Watch", "branded_jewelry" => "Branded jewelry" }.freeze

  SHOWCASE_LOCATIONS = ((1..8).map { |s| "#{s}B" } + (1..8).map { |s| "#{s}C" } + %w[M1-A M2-A O1 O2]).freeze
  STORAGE_LOCATIONS  = (%w[A D E F].flat_map { |l| (1..8).map { |s| "#{s}#{l}" } } + %w[M1-B M2-B]).freeze
  LOCATIONS = (SHOWCASE_LOCATIONS + STORAGE_LOCATIONS).freeze

  # Status codes printed on the stock cards.
  STATUS_CODES = { "in_stock" => "IN", "reserved" => "IN", "sold" => "S", "returned_to_supplier" => "RS", "out_for_repair" => "R" }.freeze

  MOVEMENT_REASONS = { "S" => "Sale", "R" => "Repair / sizing", "RS" => "Return to supplier", "M" => "Moved" }.freeze

  JEWELRY_TYPES = %w[Ring Necklace Pendant Bracelet Bangle Earrings Brooch Cufflinks Set Other].freeze
  KARATS = %w[24K 22K 21K 18K 14K 9K Platinum Silver].freeze


  # "3B", "M1-A", "O1", or with a tray number: "3B-2", "M1-A-2"
  def self.valid_location?(address)
    return false if address.blank?
    LOCATIONS.include?(address) || LOCATIONS.any? { |l| address.match?(/\A#{Regexp.escape(l)}-\d+\z/) }
  end

  def self.showcase?(address)
    SHOWCASE_LOCATIONS.any? { |l| address == l || address.to_s.start_with?("#{l}-") }
  end

  def self.supplier_for(series)
    code = SERIES.dig(series, :supplier_code)
    return unless code
    Customer.find_or_create_by!(supplier_code: code) { |c| c.name = SUPPLIERS.fetch(code) }
  end
end
