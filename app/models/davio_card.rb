# Ammar's Supplier Stock Card, Jewelry, Davio (DAV), page 1 of 5, codes 0001-0030,
# typed in from his photo on 2026-12-16. Cost in QAR, diamonds in carats, all 18K.
# Type letters on the card: B bracelet, P pendant, E earrings (to confirm with Ammar).
module DavioCard
  ROWS = [
    %w[B-00048 7.72 2.7 10450], %w[B-00176 7.25 2.64 7850], %w[B-00220 9.19 1.38 7500], %w[B-00228 9.84 1.88 8700],
    %w[B-00526 7.95 3.37 10000], %w[B-00529 8.97 3.4 10200], %w[B-00531 12.39 10.41 41000], %w[B-00602 8.27 3.32 9550],
    %w[B-00605 11.38 4.4 10800], %w[B-00617 9.02 3.45 10250], %w[B-00637 10.55 3.58 12100], %w[B-00636 12.16 3.68 13100],
    %w[B-00638 8.67 3.53 10000], %w[B-00639 7.18 2.32 8200], %w[B-00641 8.37 2.57 9250], %w[B-00640 7.8 2.5 8800],
    %w[B-00642 7.7 2.89 9000], %w[B-00643 8.36 3.6 10500], %w[B-00647 7.84 2.74 8800], %w[P-00393 28.92 5.46 23400],
    %w[E-00585 11.62 2.5 10700], %w[P-00615 6.78 0.54 4850], %w[E-00562 4.53 0.67 3600], %w[E-00486 1.5 0.36 1525],
    %w[P-00540 3.83 0.27 2750], %w[E-00620 2.8 1.13 3100], %w[P-00669 3.9 1.05 3800], %w[E-00624 2.76 0.5 2500],
    %w[P-00673 3.21 0.31 2500], %w[B-00219 6.85 2.31 8600]
  ].freeze
  TYPES = { "B" => "Bracelet", "P" => "Pendant", "E" => "Earrings" }.freeze
  SERIES = "LJ-J-DAV".freeze

  module_function

  def load!(store = Store.where("name ILIKE ?", "Laurence%").order(:id).first)
    return "No Laurence shop." unless store
    series = store.code_series.find_by(code: SERIES) or return "No #{SERIES} series."
    return "#{SERIES} already has pieces, nothing added." if Item.all_stores.exists?(series: SERIES) || Counter.where(name: "series:#{SERIES}").where("value > 0").exists?

    was = Current.store
    Current.store = store
    ActiveRecord::Base.transaction(requires_new: true) do
      rows = ROWS.map do |ref, grams, carat, cost|
        { jewelry_type: TYPES.fetch(ref[0]), karat: "18K", weight_grams: grams, diamond_carat: carat, cost_price: cost, supplier_ref: ref }
      end
      purchase = Purchase.new(store: store, supplier: series.supplier, series: SERIES, branch: store.default_branch, payment_method: "other",
                              purchased_on: Date.current, notes: "Davio supplier stock card, page 1 of 5", items_attributes: rows)
      purchase.save!
      codes = purchase.items.order(:series_number).pluck(:code, :reference_number)
      raise "codes out of order" unless codes == ROWS.each_with_index.map { |r, i| [ format("%s-%04d", SERIES, i + 1), r[0] ] }
    end
    "Added #{ROWS.size} Davio pieces #{SERIES}-0001 to -#{format('%04d', ROWS.size)}, cost #{ROWS.sum { |r| r[3].to_i }} QAR."
  ensure
    Current.store = was
  end
end
