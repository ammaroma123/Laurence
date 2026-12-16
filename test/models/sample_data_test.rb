require "test_helper"

class SampleDataTest < ActiveSupport::TestCase
  test "loads 50 customers, 50 watches and 10 jewelry, and clears them again" do
    @store = Store.seed_laurence!
    Current.store = @store
    before = [ Customer.count, Item.count, Purchase.count ]
    SampleData.load!(@store)
    assert_equal before[0] + 50, Customer.count
    assert_equal 50, Item.where(category: "watch").count
    assert_equal 10, Item.where(category: "jewelry").count
    assert_equal "LJ-W-SR-0050", Item.where(category: "watch").order(:series_number).last.code
    assert_equal "Sample data is already there.", SampleData.load!(@store)

    SampleData.clear!
    assert_equal before, [ Customer.count, Item.count, Purchase.count ]
    watch = Purchase.create!(store: @store, supplier: Customer.find_by(name: "Samer Rajeh"), series: "LJ-W-SR", payment_method: "cash",
                             items_attributes: [ { brand: "Rolex", model: "Real", location: "3B" } ]).items.first
    assert_equal "LJ-W-SR-0001", watch.code, "codes start again after sample data is cleared"
  ensure
    Current.store = nil
  end

  test "photo batch adds 5 watches with photos and 5 customers, once" do
    @store = Store.seed_laurence!
    assert_match "Added 5 watches", SampleData.load_photo_batch!(@store)
    items = Item.all_stores.where(notes: "Sample item")
    assert_equal 5, items.count
    assert items.all? { |i| i.photos.attached? }
    assert_equal 5, Customer.where("name LIKE 'Test Customer%'").count
    assert_equal "Photo watches are already there.", SampleData.load_photo_batch!(@store)
    SampleData.clear!
    assert_equal 0, Item.all_stores.where(notes: "Sample item").count
  end

  test "Davio card loads 30 pieces with the card's codes, once" do
    @store = Store.seed_laurence!
    assert_match "Added 30 Davio pieces", DavioCard.load!(@store)
    first, seventh, last = %w[LJ-J-DAV-0001 LJ-J-DAV-0007 LJ-J-DAV-0030].map { |c| Item.all_stores.find_by!(code: c) }
    assert_equal [ "B-00048", "Bracelet", "18K", 7.72, 2.7, 10_450 ],
                 [ first.reference_number, first.jewelry_type, first.karat, first.weight_grams.to_f, first.diamond_carat.to_f, first.cost_price.to_i ]
    assert_equal [ 10.41, 41_000 ], [ seventh.diamond_carat.to_f, seventh.cost_price.to_i ]
    assert_equal [ "B-00219", 8600, "Davio" ], [ last.reference_number, last.cost_price.to_i, last.supplier.name ]
    assert_equal 283_375, Item.all_stores.where(series: "LJ-J-DAV").sum(:cost_price).to_i
    assert_match "already has pieces", DavioCard.load!(@store)
  end
end
