# Sample customers and stock for trying the system. Everything it adds is
# remembered in sample_records, so clear! takes out exactly that and nothing else.
module SampleData
  FIRST = %w[Ahmed Mohammed Khalid Abdullah Hamad Nasser Saad Faisal Jassim Tamim Yousef Omar Ali Hassan Ibrahim
             Fatima Maryam Noora Aisha Sara Hessa Latifa Moza Sheikha Reem].freeze
  LAST = [ "Al-Kuwari", "Al-Marri", "Al-Sulaiti", "Al-Mannai", "Al-Naimi", "Al-Hajri", "Al-Mohannadi", "Al-Kaabi", "Al-Emadi", "Al-Ansari" ].freeze

  WATCHES = [
    [ "Rolex", "Submariner Date", "126610LN", 52_000 ], [ "Rolex", "GMT-Master II", "126710BLRO", 78_000 ],
    [ "Rolex", "Daytona", "116500LN", 125_000 ], [ "Rolex", "Datejust 41", "126334", 48_000 ],
    [ "Rolex", "Day-Date 40", "228238", 165_000 ], [ "Rolex", "Explorer II", "226570", 42_000 ],
    [ "Rolex", "Sky-Dweller", "326934", 98_000 ], [ "Rolex", "Yacht-Master 40", "126622", 56_000 ],
    [ "Patek Philippe", "Nautilus", "5711/1A", 420_000 ], [ "Patek Philippe", "Aquanaut", "5167A", 235_000 ],
    [ "Patek Philippe", "Calatrava", "5227G", 138_000 ], [ "Audemars Piguet", "Royal Oak", "15500ST", 185_000 ],
    [ "Audemars Piguet", "Royal Oak Offshore", "26470ST", 142_000 ], [ "Audemars Piguet", "Royal Oak Chronograph", "26331ST", 210_000 ],
    [ "Omega", "Speedmaster Professional", "310.30.42.50.01.001", 24_000 ], [ "Omega", "Seamaster 300M", "210.30.42.20.03.001", 19_500 ],
    [ "Omega", "Aqua Terra", "220.10.41.21.03.001", 21_000 ], [ "Cartier", "Santos Large", "WSSA0018", 28_500 ],
    [ "Cartier", "Tank Must", "WSTA0041", 13_500 ], [ "Cartier", "Ballon Bleu 42", "WSBB0025", 26_000 ],
    [ "Richard Mille", "RM 011", "RM011", 780_000 ], [ "Vacheron Constantin", "Overseas", "4500V", 135_000 ],
    [ "Hublot", "Big Bang", "301.SX.1170.RX", 46_000 ], [ "IWC", "Portugieser Chronograph", "IW371605", 29_000 ],
    [ "Panerai", "Luminor Marina", "PAM01312", 27_500 ], [ "Tudor", "Black Bay 58", "M79030N", 13_800 ],
    [ "Breitling", "Navitimer B01", "AB0138211B1P1", 31_000 ], [ "Jaeger-LeCoultre", "Reverso Classic", "Q3858520", 34_000 ],
    [ "Chopard", "Alpine Eagle", "298600-3001", 52_500 ], [ "Bvlgari", "Octo Finissimo", "103431", 49_000 ]
  ].freeze

  JEWELRY = [
    [ "Ring", "18K", 6.2, "Diamond 1.00ct", 18_500 ], [ "Necklace", "18K", 14.8, "Diamond 2.10ct", 42_000 ],
    [ "Bracelet", "18K", 22.5, "Diamond 3.00ct", 58_000 ], [ "Earrings", "18K", 5.4, "Diamond 0.80ct", 14_500 ],
    [ "Pendant", "18K", 3.9, "Emerald 1.20ct", 16_800 ], [ "Bangle", "21K", 31.0, nil, 13_900 ],
    [ "Ring", "Platinum", 7.1, "Diamond 2.00ct", 74_000 ], [ "Set", "18K", 48.3, "Ruby 4.50ct", 96_000 ],
    [ "Brooch", "18K", 9.6, "Sapphire 1.80ct", 27_500 ], [ "Cufflinks", "18K", 11.2, "Onyx", 9_800 ]
  ].freeze

  SHOWCASE = (1..8).flat_map { |n| [ "#{n}B", "#{n}C" ] } + %w[M1-A M2-A O1 O2]

  module_function

  def loaded? = SampleRecord.exists?

  def load!(store = Store.ordered.first)
    return "Sample data is already there." if loaded?
    return "No shop yet." unless store

    was = Current.store
    Current.store = store
    ActiveRecord::Base.transaction(requires_new: true) do
      customers(store)
      stock(store, category: "watch", count: 50)
      stock(store, category: "jewelry", count: 10)
    end
    "Added #{SampleRecord.where(record_type: 'Customer').count} customers and #{SampleRecord.where(record_type: 'Item').count} pieces to #{store.name}."
  ensure
    Current.store = was
  end

  def customers(_store)
    50.times do |i|
      c = Customer.create!(name: "#{FIRST[i % FIRST.size]} #{LAST[(i * 7 + i / FIRST.size) % LAST.size]}",
                           phone: format("55%06d", 100_000 + i * 7_919), id_type: i.even? ? "QID" : "Passport",
                           national_id: i.even? ? format("2%02d634%05d", 70 + i % 30, 10_000 + i * 613) : format("P%07d", 1_000_000 + i * 48_611),
                           notes: "Sample customer")
      remember(c)
    end
  end

  def stock(store, category:, count:)
    series = store.code_series.where(category: category).order(Arel.sql("CASE ownership WHEN 'own' THEN 0 WHEN 'supplier' THEN 1 ELSE 2 END"), :position).first
    return unless series
    supplier = series.supplier || Customer.find_by(id: SampleRecord.where(record_type: "Customer").order(:id).pick(:record_id))
    branch = store.default_branch
    rows = count.times.map do |i|
      base = { cost_price: nil, notes: "Sample item" }
      base[:location] = SHOWCASE[i % SHOWCASE.size] if store.uses_shelf_map
      if category == "jewelry"
        type, karat, grams, stones, price = JEWELRY[i % JEWELRY.size]
        base.merge(jewelry_type: type, karat: karat, weight_grams: grams, stones: (stones unless stones.to_s.start_with?("Diamond")), diamond_carat: stones.to_s[/Diamond ([\d.]+)ct/, 1],
                   diamond_color: (%w[F G H][i % 3] if stones.to_s.start_with?("Diamond")), diamond_clarity: (%w[VVS2 VS1 VS2][i % 3] if stones.to_s.start_with?("Diamond")), asking_price: price, cost_price: (price * 0.7).round(-2))
      else
        brand, model, ref, price = WATCHES[i % WATCHES.size]
        price += (i / WATCHES.size) * 1500
        base.merge(brand: brand, model: model, reference_number: ref, serial_number: format("SMP%05d", 10_000 + i * 137), year: (2018 + i % 8).to_s,
                   condition: Item::CONDITIONS[i % 4], box: i % 3 != 0, papers: i.even?, asking_price: price, cost_price: (price * 0.82).round(-2))
      end
    end
    rows.each_slice(10) do |slice|
      purchase = Purchase.new(store: store, supplier: supplier, series: series.code, branch: branch, payment_method: "cash",
                              purchased_on: Date.current, notes: "Sample stock", items_attributes: slice)
      purchase.save!
      remember(purchase)
      purchase.items.each { |it| remember(it) }
    end
  end

  # Ammar's own five watches (his photos) and five test customers, 2026-12-16.
  PHOTO_WATCHES = [
    { brand: "Hublot", model: "Classic Fusion Titanium", cost_price: 16500, condition: "Very good", photo: "hublot-classic-fusion.jpg" },
    { brand: "Audemars Piguet", model: "Royal Oak Chronograph Rose Gold", cost_price: 230000, serial_number: "MW5948W", condition: "Unworn", papers: true, photo: "ap-royal-oak-chrono.jpg" },
    { brand: "Rolex", model: "Oyster Perpetual 41 Green", cost_price: 35000, reference_number: "124300", serial_number: "6011D4G9", year: "2022", condition: "Excellent",
      box: true, papers: true, photo: "rolex-op-124300.jpg" },
    { brand: "A. Lange & Söhne", model: "Grand Lange 1", cost_price: 110000, condition: "Excellent", box: true, photo: "lange-grand-lange-1.jpg" },
    { brand: "Rolex", model: "Yacht-Master 40 Rhodium", cost_price: 49000, reference_number: "126622", condition: "Excellent", box: true, papers: true, photo: "rolex-yacht-master.jpg" }
  ].freeze
  TEST_CUSTOMERS = [ [ "Test Customer One", "33110001" ], [ "Test Customer Two", "33110002" ], [ "Test Customer Three", "33110003" ],
                     [ "Test Customer Four", "33110004" ], [ "Test Customer Five", "33110005" ] ].freeze

  def load_photo_batch!(store = Store.ordered.first)
    return "No shop yet." unless store
    return "Photo watches are already there." if Item.all_stores.exists?(serial_number: "6011D4G9")

    was = Current.store
    Current.store = store
    ActiveRecord::Base.transaction(requires_new: true) do
      TEST_CUSTOMERS.each { |name, phone| remember(Customer.create!(name: name, phone: phone, notes: "Sample customer")) }
      series = store.code_series.where(category: "watch").order(:position).first
      supplier = series.supplier || Customer.find_by!(name: TEST_CUSTOMERS.first.first)
      rows = PHOTO_WATCHES.each_with_index.map do |w, i|
        attrs = w.except(:photo).merge(notes: "Sample item")
        attrs[:location] = SHOWCASE[i] if store.uses_shelf_map
        attrs
      end
      purchase = Purchase.new(store: store, supplier: supplier, series: series.code, branch: store.default_branch, payment_method: "cash",
                              purchased_on: Date.current, notes: "Sample stock", items_attributes: rows)
      purchase.save!
      remember(purchase)
      purchase.items.sort_by(&:series_number).each_with_index do |item, i|
        remember(item)
        file = Rails.root.join("db/sample_photos", PHOTO_WATCHES[i][:photo])
        item.photos.attach(io: File.open(file), filename: file.basename.to_s, content_type: "image/jpeg")
      end
    end
    "Added 5 watches with photos and 5 test customers to #{store.name}."
  ensure
    Current.store = was
  end

  # The amounts on the photo watches are Ammar's cost, not a selling price
  # (the price is decided on the invoice): move them over.
  def photo_prices_to_cost!
    ids = SampleRecord.where(record_type: "Item").pluck(:record_id)
    moved = PHOTO_WATCHES.sum do |w|
      Item.all_stores.where(id: ids, brand: w[:brand], model: w[:model], cost_price: 0).update_all(cost_price: w[:cost_price], asking_price: nil)
    end
    Purchase.all_stores.where(id: Item.all_stores.where(id: ids).select(:purchase_id)).find_each do |pu|
      pu.update_columns(total: Item.all_stores.where(purchase_id: pu.id).sum(:cost_price))
    end
    moved
  end

  def remember(record) = SampleRecord.create!(record_type: record.class.name, record_id: record.id)

  # Takes the sample data out again. A sample piece that was sold, returned or
  # otherwise used since is real history now, so it stays (and so does its code).
  def clear!
    ids = ->(type) { SampleRecord.where(record_type: type).pluck(:record_id) }
    kept = 0
    ActiveRecord::Base.transaction do
      Item.all_stores.where(id: ids.("Item")).find_each do |item|
        if SaleItem.exists?(item_id: item.id) || item.status != "in_stock"
          kept += 1
          next
        end
        Movement.unscoped.where(item_id: item.id).delete_all
        ItemCost.where(item_id: item.id).delete_all
        item.photos.purge if item.respond_to?(:photos)
        item.delete
      end
      Purchase.all_stores.where(id: ids.("Purchase")).find_each { |pu| pu.delete unless Item.all_stores.exists?(purchase_id: pu.id) }
      Customer.where(id: ids.("Customer")).find_each do |c|
        used = Sale.all_stores.exists?(customer_id: c.id) || Purchase.all_stores.exists?(supplier_id: c.id) || Item.all_stores.exists?(supplier_id: c.id)
        used ? kept += 1 : c.delete
      end
      SampleRecord.delete_all
      rewind_counters
    end
    "Sample data removed#{kept.positive? ? " (#{kept} records kept because they were used)" : ''}."
  end

  # Codes run in order and are never reused, but sample pieces never existed:
  # put each counter back to the highest number still in use.
  def rewind_counters
    Store.find_each do |store|
      store.code_series.each do |cs|
        top = Item.all_stores.where(series: cs.code).maximum(:series_number).to_i
        Counter.where(name: "series:#{cs.code}").update_all(value: top)
      end
      top = Purchase.all_stores.where(store_id: store.id).pluck(:number).map { |n| n[/\d+/].to_i }.max.to_i
      Counter.where(name: "purchase:#{store.id}").update_all(value: top)
    end
  end
end
