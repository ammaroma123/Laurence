require "test_helper"

class BuyAndSellTest < ActionDispatch::IntegrationTest
  setup { sign_in }

  test "home page shows quick buttons" do
    get root_path
    assert_response :success
    assert_select "a", text: /Sell a watch/
    assert_select "a", text: /Buy a watch/
    assert_select "a", text: /Add customer/
  end

  test "buy a watch with photos from a new seller, then sell it to a new buyer" do
    photo = fixture_file_upload("watch.jpg", "image/jpeg")
    post purchases_path, params: { purchase: {
      new_customer_name: "Khalid", new_customer_phone: "+974 5555 1234", payment_method: "cash", purchased_on: Date.current,
      watches_attributes: { "0" => { brand: "Rolex", model: "Submariner", reference_number: "126610LN", serial_number: "ABC123",
                                     cost_price: "40000", asking_price: "52000", box: "1", papers: "1", photos: [ photo ] } }
    } }
    watch = Watch.last
    assert_redirected_to watch_path(watch)
    assert_equal "W-00001", watch.code
    assert watch.photos.attached?
    assert_equal "Khalid", watch.supplier.name
    assert_equal "+97455551234", watch.supplier.phone
    assert_equal 40000, Purchase.last.total
    assert_equal "P-0001", Purchase.last.number

    # Picking the watch on the Sell screen shows who we bought it from
    get new_sale_path(watch_id: watch.id)
    assert_response :success
    assert_match "Bought from", response.body
    assert_match "Khalid", response.body

    # Search finds it by reference
    get lookup_watches_path(q: "126610"), as: :json
    assert_equal watch.id, response.parsed_body.first["id"]

    post sales_path, params: { sale: { watch_id: watch.id, new_customer_name: "Sara", new_customer_phone: "33334444",
                                       price: "50000", amount_paid: "20000", payment_method: "card", sold_on: Date.current } }
    sale = Sale.last
    assert_redirected_to sale_path(sale)
    assert_equal "INV-0001", sale.number
    assert_equal "Sara", sale.customer.name
    assert_equal "partial", sale.status
    assert watch.reload.sold?

    # Can't sell it twice
    post sales_path, params: { sale: { watch_id: watch.id, customer_id: sale.customer_id, price: "1" } }
    assert_response :unprocessable_entity

    post sale_payments_path(sale), params: { payment: { amount: "30000", method: "cash" } }
    assert_equal "paid", sale.reload.status

    get sale_path(sale)
    assert_response :success

    post cancel_sale_path(sale)
    assert sale.reload.cancelled?
    assert watch.reload.in_stock?
  end

  test "existing customer is reused when the same phone is typed" do
    c = Customer.create!(name: "Khalid", phone: "55551234")
    post purchases_path, params: { purchase: { new_customer_name: "Khalid A", new_customer_phone: "5555 1234",
      watches_attributes: { "0" => { brand: "Omega", cost_price: "9000" } } } }
    assert_equal c, Watch.last.supplier
    assert_equal 1, Customer.count
  end

  test "customer with history cannot be deleted" do
    post purchases_path, params: { purchase: { new_customer_name: "Ali", watches_attributes: { "0" => { brand: "Tudor", cost_price: "5000" } } } }
    delete customer_path(Customer.last)
    assert Customer.exists?(name: "Ali")
  end

  test "pages load" do
    [ watches_path, customers_path, sales_path, purchases_path, new_purchase_path, new_sale_path, new_customer_path, users_path ].each do |path|
      get path
      assert_response :success, path
    end
  end

  test "watches switch between available and all stock" do
    Watch.create!(brand: "Rolex", model: "Daytona", status: "sold")
    Watch.create!(brand: "Omega", model: "Speedmaster")
    get watches_path
    assert_match "Speedmaster", response.body
    assert_no_match "Daytona", response.body
    get watches_path(view: "all")
    assert_match "Daytona", response.body
  end

  test "customer page shows full history and what they owe" do
    post purchases_path, params: { purchase: { new_customer_name: "Ali", new_customer_phone: "5000",
      watches_attributes: { "0" => { brand: "Tudor", model: "Black Bay", cost_price: "5000" } } } }
    ali = Customer.last
    w2 = Watch.create!(brand: "Cartier", model: "Santos")
    post sales_path, params: { sale: { watch_id: w2.id, customer_id: ali.id, price: "20000", amount_paid: "5000" } }
    get customer_path(ali)
    assert_response :success
    assert_match "Black Bay", response.body
    assert_match "Santos", response.body
    assert_match "15,000.00 QAR", response.body
  end
end
