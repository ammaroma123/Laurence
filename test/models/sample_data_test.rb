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
end
