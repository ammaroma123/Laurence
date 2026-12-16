require "test_helper"

class StoresTest < ActionDispatch::IntegrationTest
  setup do
    @owner = sign_in
    @watch_shop = Store.create!(name: "Chrono", invoice_prefix: "W")
    @doha = @watch_shop.default_branch
    @dubai = @watch_shop.branches.create!(name: "Dubai", currency: "AED", rate_to_qar: "0.99")
    @watch_shop.code_series.create!(code: "CW", name: "Our watches", category: "watch", ownership: "own")
  end

  def add_watches(store, where:, models:)
    post switch_store_path(store)
    post purchases_path, params: { purchase: { series: store.code_series.first.code, payment_method: "cash", new_customer_name: "Seller", whereabouts: where,
                                               items_attributes: models.each_with_index.to_h { |(m, price), n| [ n.to_s, { brand: "Rolex", model: m, cost_price: price, asking_price: price } ] } } }
  end

  test "the owner can open Stores with one city and add Dubai from there" do
    post switch_store_path(@store)
    get root_path
    assert_select "a[href='#{stock_where_path}']", text: "Stores"
    get stock_where_path
    assert_response :success
    assert_match "Add a city", response.body
    assert_difference -> { @store.branches.count } => 1 do
      post branches_path, params: { branch: { name: "Dubai", currency: "AED", rate_to_qar: "0.99" } }
    end
    follow_redirect!
    assert_match "Dubai added", response.body
  end

  test "stock list searches while typing and ends with what the piece cost" do
    add_watches(@watch_shop, where: "#{@doha.id}:", models: [ [ "GMT", "50000" ] ])
    item = Item.last
    item.update!(asking_price: nil)
    item.item_costs.create!(description: "Transport", amount: 500, spent_on: Date.current)
    get items_path
    assert_select "th", text: "Cost"
    assert_select "th", text: "Price", count: 0
    assert_select "turbo-frame#stock_list td", text: /50,500/
    assert_select "form[data-turbo-frame='stock_list'] input[name=q][oninput]"
    assert_select "button", text: "Search", count: 0
    get stock_where_path
    assert_match "50,500", response.body
  end

  test "stores keep their stock and invoices apart" do
    add_watches(@watch_shop, where: "#{@doha.id}:", models: [ [ "GMT", "50000" ] ])
    assert_equal "CW-0001", Item.all_stores.last.code
    get items_path
    assert_match "GMT", response.body

    post switch_store_path(@store)
    get items_path
    assert_no_match "GMT", response.body
    get items_path(stores: "all")
    assert_match "GMT", response.body
    assert_match "Chrono", response.body

    post switch_store_path(@watch_shop)
    post sales_path, params: { sale: { item_id: Item.all_stores.last.id, new_customer_name: "Buyer", price: "50000", payment_method: "cash" } }
    assert_equal "W-0001", Sale.all_stores.last.number
  end

  test "holders tree: Dubai, Naji and the people Naji passed watches to, each with its worth" do
    post switch_store_path(@watch_shop)
    post branch_holders_path(@dubai), params: { holder: { name: "Naji" } }
    naji = Holder.find_by!(name: "Naji")
    post branch_holders_path(@dubai), params: { holder: { name: "Ali", parent_id: naji.id } }
    ali = Holder.find_by!(name: "Ali")

    add_watches(@watch_shop, where: "#{@dubai.id}:#{naji.id}", models: [ [ "Daytona", "100000" ] ])
    add_watches(@watch_shop, where: "#{@dubai.id}:#{ali.id}", models: [ [ "Sub", "40000" ], [ "Explorer", "30000" ] ])

    assert_equal 3, naji.all_items.count
    assert_equal 2, ali.all_items.count
    assert_equal "Dubai · Naji · Ali", Item.find_by(model: "Sub").whereabouts

    get stock_where_path
    assert_match "170,000.00 AED", response.body
    get branch_path(@dubai)
    assert_match "170,000.00 AED", response.body
    assert_match "70,000.00 AED", response.body
    get holder_path(ali)
    assert_match "Explorer", response.body
    assert_no_match "Daytona", response.body

    get items_path(q: "Explorer")
    assert_match "Dubai · Naji · Ali", response.body
  end

  test "the sell search also finds the owner's pieces in other shops" do
    add_watches(@watch_shop, where: "#{@dubai.id}:", models: [ [ "Yacht-Master", "60000" ] ])
    post switch_store_path(@store)
    get lookup_items_path(q: "yacht"), as: :json
    row = response.parsed_body.first
    assert row["other_store"]
    assert_equal "Chrono", row["store"]
    assert_equal "Dubai", row["whereabouts"]
  end

  test "extra costs add up, cost can come later, and they count in profit" do
    add_watches(@watch_shop, where: "#{@doha.id}:", models: [ [ "Explorer", "" ] ])
    item = Item.last
    assert_equal 0, item.cost_price
    patch item_path(item), params: { item: { brand: "Rolex", cost_price: "30000", asking_price: "40000" } }
    post item_item_costs_path(item), params: { item_cost: { description: "Transport", amount: "500" } }
    post item_item_costs_path(item), params: { item_cost: { description: "Service", amount: "1500" } }
    assert_equal 32_000, item.reload.total_cost
    get item_path(item)
    assert_match "Transport", response.body
    assert_match "32,000.00 QAR", response.body

    post sales_path, params: { sale: { item_id: item.id, new_customer_name: "B", price: "40000", amount_paid: "40000", payment_method: "cash" } }
    get sales_report_path
    assert_match "8,000.00 QAR", response.body # 40000 - 32000
  end

  test "watches outside Doha show yellow, sold ones red, with the seller's name" do
    add_watches(@watch_shop, where: "#{@dubai.id}:", models: [ [ "Milgauss", "20000" ] ])
    add_watches(@watch_shop, where: "#{@doha.id}:", models: [ [ "Air-King", "20000" ] ])
    get items_path(view: "all")
    assert_select "tr[class*=bg-amber-50]", text: /Milgauss/
    assert_match "from Seller", response.body
    air = Item.find_by(model: "Air-King")
    post sales_path, params: { sale: { item_id: air.id, new_customer_name: "B", price: "20000", payment_method: "cash" } }
    get items_path(view: "all")
    assert_select "tr[class*=bg-rose-50]", text: /Air-King/
    add_watches(@watch_shop, where: "#{@doha.id}:", models: [ [ "Oyster", "9000" ] ])
    get items_path(view: "all")
    order = %w[Oyster Milgauss Air-King].map { |m| response.body.index(m) }
    assert_equal order.sort, order, "Doha first, then outside, then sold"
  end

  test "QAR / USD switch shows prices in dollars, invoice stays in riyals" do
    add_watches(@watch_shop, where: "#{@dubai.id}:", models: [ [ "Sky-Dweller", "36500" ] ])
    add_watches(@watch_shop, where: "#{@doha.id}:", models: [ [ "Datejust", "36500" ] ])
    patch display_currency_path(currency: "USD")
    get items_path
    assert_match "10,000.00 USD", response.body   # 36,500 QAR / 3.65
    assert_match "9,900.00 USD", response.body    # 36,500 AED * 0.99 / 3.65
    post sales_path, params: { sale: { item_id: Item.find_by(model: "Datejust").id, new_customer_name: "B", price: "36500", payment_method: "cash" } }
    get invoice_sale_path(Sale.all_stores.last)
    assert_match "36,500.00 QAR", response.body
    patch display_currency_path(currency: "QAR")
    get items_path
    assert_match "36,500.00 AED", response.body
  end

  test "moving a watch to another person logs it" do
    post switch_store_path(@watch_shop)
    add_watches(@watch_shop, where: "#{@doha.id}:", models: [ [ "Day-Date", "90000" ] ])
    item = Item.last
    post branch_holders_path(@dubai), params: { holder: { name: "Naji" } }
    patch item_path(item), params: { item: { brand: "Rolex", whereabouts: "#{@dubai.id}:#{Holder.last.id}" } }
    assert_equal @dubai, item.reload.branch
    assert_equal "Now in Dubai · Naji", item.movements.last.details
  end

  test "staff only see their own store" do
    staff = User.create!(email_address: "s@test.qa", password: "secret123", role: "staff", store: @store)
    delete session_path
    sign_in staff
    post switch_store_path(@watch_shop)
    assert_response :not_found
    get stores_path
    assert_redirected_to root_path
  end

  test "owner adds a store with a code series" do
    post stores_path, params: { store: { name: "Third", invoice_prefix: "t3" } }
    store = Store.last
    assert_equal "T3", store.invoice_prefix
    assert_equal 1, store.branches.count
    post store_code_series_index_path(store), params: { code_series: { code: "t3-w", name: "Watches", category: "watch", ownership: "own" } }
    assert_equal "T3-W", store.code_series.last.code
    patch store_path(store), params: { store: { branches_attributes: { "1" => { name: "Hong Kong", currency: "HKD", rate_to_qar: "0.47" } } } }
    assert_equal %w[Third Hong\ Kong], store.branches.reload.map(&:name)
  end
end
