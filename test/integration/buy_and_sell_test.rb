require "test_helper"

class BuyAndSellTest < ActionDispatch::IntegrationTest
  setup { @owner = sign_in }

  def add_stock(series:, items:, **extra)
    post purchases_path, params: { purchase: { series: series, payment_method: "cash", purchased_on: Date.current,
                                               items_attributes: items.each_with_index.to_h { |i, n| [ n.to_s, i ] } }.merge(extra) }
  end

  test "home page shows the main buttons, without icons" do
    get root_path
    assert_response :success
    assert_select "[data-item-picker-sell-url-value=?] input[data-item-picker-target=query]", new_sale_path
    assert_select "a", text: /Add stock/
    assert_select "a", text: /Add customer/
    assert_select "a", text: /Daily count/
    assert_no_match(/[\u{1F300}-\u{1FAFF}]/, response.body)
  end

  test "watch from Samer Rajeh gets the next LJ-W-SR code, supplier filled in, then sold with a log line" do
    photo = fixture_file_upload("watch.jpg", "image/jpeg")
    add_stock(series: "LJ-W-SR", items: [
      { brand: "Rolex", model: "Submariner", reference_number: "126610LN", serial_number: "ABC123", cost_price: "40000",
        asking_price: "52000", box: "1", papers: "1", location: "3B", photos: [ photo ] },
      { brand: "Tudor", model: "Black Bay", cost_price: "9000", location: "3B-2" }
    ])
    rolex, tudor = Item.order(:id).last(2)
    assert_equal "LJ-W-SR-0001", rolex.code
    assert_equal "LJ-W-SR-0002", tudor.code
    assert_equal "watch", rolex.category
    assert_equal "Samer Rajeh", rolex.supplier.name
    assert_equal "SR", rolex.supplier.supplier_code
    assert rolex.photos.attached?
    assert_equal "3B", rolex.location

    get new_sale_path(item_id: rolex.id)
    assert_match "Samer Rajeh", response.body

    post sales_path, params: { sale: { item_id: rolex.id, new_customer_name: "Sara", new_customer_phone: "33334444",
                                       price: "50000", amount_paid: "20000", payment_method: "card" } }
    sale = Sale.last
    assert_redirected_to sale_path(sale)
    assert rolex.reload.sold?
    assert_nil rolex.location
    line = rolex.movements.last
    assert_equal "S", line.reason
    assert_equal "3B", line.from_location
    assert line.open?, "sale line stays open until paid"

    post sale_payments_path(sale), params: { payment: { amount: "30000", method: "cash" } }
    assert sale.reload.bank?, "the card part still waits for the bank"
    post confirm_sale_payment_path(sale, sale.payments.find_by!(method: "card")), params: { received: "20000" }
    assert sale.reload.paid?
    assert_not line.reload.open?

    post cancel_sale_path(sale)
    assert rolex.reload.in_stock?
    assert_equal "3B", rolex.location
  end

  test "jewelry series need type, codes never skip on a failed save" do
    add_stock(series: "LJ-J", items: [ { model: "x", cost_price: "100", location: "1B" } ], new_customer_name: "Walk in")
    assert_response :unprocessable_entity
    add_stock(series: "LJ-J", items: [ { jewelry_type: "Ring", karat: "18K", weight_grams: "4.2", stones: "Diamond 0.5ct", cost_price: "3000", location: "M1-A" } ],
              new_customer_name: "Walk in")
    ring = Item.last
    assert_equal "LJ-J-0001", ring.code
    assert_equal "18K Ring", ring.title
  end

  test "consignment keeps the receipt number and location must be on the map" do
    add_stock(series: "LJ-CJ", receipt_number: "R-55", new_customer_name: "Mona",
              items: [ { jewelry_type: "Necklace", cost_price: "8000", location: "9Z" } ])
    assert_response :unprocessable_entity
    add_stock(series: "LJ-CJ", receipt_number: "R-55", new_customer_name: "Mona",
              items: [ { jewelry_type: "Necklace", cost_price: "8000", location: "O1" } ])
    item = Item.last
    assert item.consignment?
    assert_equal "R-55", item.receipt_number
    assert_equal "LJ-CJ-0001", item.code
  end

  test "move, repair and return are logged" do
    add_stock(series: "LJ-J-DAV", items: [ { jewelry_type: "Bracelet", cost_price: "2000", location: "2C" } ])
    item = Item.last
    assert_equal "Davio", item.supplier.name

    post move_item_path(item), params: { location: "5D" }
    assert_equal "5D", item.reload.location
    assert_equal %w[M], item.movements.pluck(:reason)

    post send_out_item_path(item), params: { reason: "R", details: "Ali repairs" }
    assert item.reload.out_for_repair?
    post bring_back_item_path(item), params: { location: "2C" }
    assert item.reload.in_stock?
    assert_equal "2C", item.location
    assert Movement.open.none?

    post send_out_item_path(item), params: { reason: "RS" }
    assert item.reload.returned_to_supplier?
  end

  test "daily count cannot close with an unexplained difference" do
    add_stock(series: "LJ-J", new_customer_name: "X", items: [ { jewelry_type: "Ring", cost_price: "1", location: "1B" } ])
    post count_sheets_path
    sheet = CountSheet.last
    get count_sheet_path(sheet)
    assert_response :success
    lc = sheet.location_counts.find_by(location: "1B")
    assert_equal 1, lc.reload.expected

    counts = sheet.location_counts.to_h { |c| [ c.id.to_s, { morning_count: c.expected, evening_count: c.expected } ] }
    counts[lc.id.to_s] = { morning_count: 1, evening_count: 0 }
    patch count_sheet_path(sheet), params: { counts: counts }
    post close_count_sheet_path(sheet)
    assert_not sheet.reload.closed?

    counts[lc.id.to_s][:note] = "Shown to customer in office, back next morning"
    patch count_sheet_path(sheet), params: { counts: counts }
    post close_count_sheet_path(sheet)
    assert sheet.reload.closed?
  end

  test "supplier card, tray card and movement log pages" do
    add_stock(series: "LJ-BJ-SR", items: [ { brand: "Cartier", model: "Love", cost_price: "15000", location: "4C" } ])
    supplier = Item.last.supplier
    get supplier_path(supplier)
    assert_response :success
    assert_match "15,000.00 QAR", response.body
    get tray_card_path("4C")
    assert_match Item.last.code, response.body
    get movements_path
    assert_response :success
  end

  test "staff don't see cost" do
    add_stock(series: "LJ-W-SR", items: [ { brand: "Omega", cost_price: "12345", location: "1C" } ])
    staff = User.create!(email_address: "staff@test.qa", password: "secret123", role: "staff", store: @store)
    delete session_path
    sign_in(staff)
    get item_path(Item.last)
    assert_no_match "12,345", response.body
    get supplier_path(Item.last.supplier)
    assert_no_match "12,345", response.body
  end

  test "customer with history cannot be deleted and shows history" do
    add_stock(series: "LJ-J", new_customer_name: "Ali", new_customer_phone: "5000", items: [ { jewelry_type: "Ring", cost_price: "500", location: "1B" } ])
    ali = Customer.find_by(name: "Ali")
    delete customer_path(ali)
    assert Customer.exists?(ali.id)
    get customer_path(ali)
    assert_match "Ring", response.body
  end

  test "available / all switch" do
    add_stock(series: "LJ-W-SR", items: [ { brand: "Rolex", model: "Daytona", cost_price: "1", location: "1B" },
                                          { brand: "Omega", model: "Speedmaster", cost_price: "1", location: "1B" } ])
    Item.find_by(model: "Daytona").update!(status: "sold")
    get items_path
    assert_match "Speedmaster", response.body
    assert_no_match "Daytona", response.body
    get items_path(view: "all")
    assert_match "Daytona", response.body
  end

  test "pages load" do
    [ items_path, customers_path, sales_path, purchases_path, new_purchase_path, new_sale_path, new_customer_path,
      users_path, count_sheets_path, movements_path, tray_cards_path, suppliers_path, stores_path, edit_store_path(@store), new_store_path ].each do |path|
      get path
      assert_response :success, path
    end
  end
end
