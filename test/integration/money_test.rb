require "test_helper"

class MoneyTest < ActionDispatch::IntegrationTest
  setup { @owner = sign_in }

  def stock_and_sell(price:, discount: nil, paid: nil)
    post purchases_path, params: { purchase: { series: "LJ-W-SR", payment_method: "cash", purchased_on: Date.current,
                                               items_attributes: { "0" => { brand: "Omega", model: "Speedmaster", cost_price: "15000", location: "2B" } } } }
    item = Item.last
    post sales_path, params: { sale: { item_id: item.id, new_customer_name: "Khalid", price: price, discount: discount,
                                       amount_paid: paid, payment_method: "cash" } }
    [ item, Sale.last ]
  end

  test "discount lowers the total and shows on the bilingual invoice" do
    _item, sale = stock_and_sell(price: "20000", discount: "1500", paid: "18500")
    assert_equal 18_500, sale.total
    assert_equal 1500, sale.discount
    assert sale.paid?

    get invoice_sale_path(sale)
    assert_response :success
    assert_match "الخصم", response.body
    assert_match "رقم الفاتورة", response.body
    assert_match "18,500.00 QAR", response.body
    assert_match "Eighteen thousand five hundred Qatari riyals only", response.body
    assert_match "فقط ثمانية عشر ألفاً وخمسمائة ريال قطري لا غير", response.body
    assert_match "الهوية / الجواز", response.body
  end

  test "two pieces go on one invoice, each with its own price" do
    post purchases_path, params: { purchase: { series: "LJ-W-SR", payment_method: "cash", purchased_on: Date.current,
                                               items_attributes: { "0" => { brand: "Omega", model: "Speedmaster", cost_price: "15000", location: "2B" },
                                                                   "1" => { brand: "Rolex", model: "Datejust", cost_price: "30000", location: "2C" } } } }
    first, second = Item.order(:id).last(2)

    get new_sale_path(item_id: first.id)
    assert_response :success
    assert_match "Add another piece to this invoice", response.body
    get item_row_sales_path(item_id: second.id)
    assert_response :success
    assert_match second.code, response.body
    assert_match "sale[prices][#{second.id}]", response.body

    post sales_path, params: { sale: { item_ids: [ first.id, second.id ], prices: { first.id => "20,000", second.id => "" },
                                       new_customer_name: "Khalid", payment_method: "cash" } }
    assert_response :unprocessable_entity
    assert_match "Enter the selling price for #{second.code}", response.body
    assert_match second.code, response.body
    assert first.reload.in_stock?

    post sales_path, params: { sale: { item_ids: [ first.id, second.id ], prices: { first.id => "20,000", second.id => "45000" },
                                       discount: "5000", amount_paid: "60000", new_customer_name: "Khalid", payment_method: "cash" } }
    sale = Sale.last
    assert_redirected_to sale_path(sale)
    assert_equal [ 20_000, 45_000 ], sale.sale_items.order(:id).map(&:price)
    assert_equal 60_000, sale.total
    assert sale.paid?
    assert first.reload.sold? && second.reload.sold?
    assert_equal 1, first.movements.where(reason: "S", sale: sale).count
    assert_equal 1, second.movements.where(reason: "S", sale: sale).count

    get invoice_sale_path(sale)
    assert_match first.code, response.body
    assert_match second.code, response.body
    assert_match "Sixty thousand Qatari riyals only", response.body

    # One of the two comes back; the other stays sold.
    post sale_sale_returns_path(sale), params: { sale_return: { refund_amount: "20000", refund_method: "cash", reason: "Changed mind",
                                                               items: { first.id.to_s => { selected: "1", back_to_location: "2B" } } } }
    assert first.reload.in_stock?
    assert second.reload.sold?
    assert_equal [ second.id ], sale.reload.returnable_sale_items.map(&:item_id)
  end

  test "discount bigger than the price is refused" do
    post purchases_path, params: { purchase: { series: "LJ-W-SR", payment_method: "cash",
                                               items_attributes: { "0" => { brand: "Omega", model: "X", cost_price: "1", location: "2B" } } } }
    post sales_path, params: { sale: { item_id: Item.last.id, new_customer_name: "K", price: "100", discount: "200", payment_method: "cash" } }
    assert_response :unprocessable_entity
  end

  test "return puts the item back, logs it, records the refund and blocks cancel" do
    item, sale = stock_and_sell(price: "20000", paid: "20000")
    get new_sale_sale_return_path(sale)
    assert_response :success

    post sale_sale_returns_path(sale), params: { sale_return: { refund_amount: "19000", refund_method: "cash", reason: "Changed mind",
                                                               items: { item.id.to_s => { selected: "1", back_to_location: "4c" } } } }
    ret = SaleReturn.last
    assert_redirected_to sale_return_path(ret)
    assert_equal "RET-0001", ret.number
    assert item.reload.in_stock?
    assert_equal "4C", item.location
    assert_equal "Returned by customer · RET-0001 · #{sale.number}", item.movements.order(:id).last.details
    assert_equal 19_000, sale.reload.refunded
    assert_empty sale.returnable_sale_items

    post cancel_sale_path(sale)
    assert_not sale.reload.cancelled?
    get sale_returns_path
    assert_match "RET-0001", response.body
  end

  test "return needs a valid location" do
    item, sale = stock_and_sell(price: "500")
    post sale_sale_returns_path(sale), params: { sale_return: { refund_amount: "0", refund_method: "cash",
                                                               items: { item.id.to_s => { selected: "1", back_to_location: "ZZ" } } } }
    assert_response :unprocessable_entity
    assert item.reload.sold?
  end

  test "expenses add up and only the owner deletes" do
    post expenses_path, params: { expense: { amount: "3000", category: "Rent", spent_on: Date.current, paid_by: "bank_transfer", description: "Dec" } }
    assert_redirected_to expenses_path
    post expenses_path, params: { expense: { amount: "", category: "Rent", spent_on: Date.current, paid_by: "cash" } }
    assert_response :unprocessable_entity
    get expenses_path
    assert_match "3,000.00 QAR", response.body

    staff = User.create!(email_address: "staff@test.qa", password: "secret123", role: "staff", name: "Ali", store: @store)
    delete session_path
    sign_in staff
    delete expense_path(Expense.last)
    assert Expense.exists?
  end

  test "sales report shows profit to owner only and exports Excel" do
    stock_and_sell(price: "20000", paid: "20000")
    post expenses_path, params: { expense: { amount: "1000", category: "Rent", spent_on: Date.current, paid_by: "cash" } }
    get sales_report_path
    assert_response :success
    assert_match "Gross profit", response.body
    assert_match "5,000.00 QAR", response.body # 20000 - 15000 cost
    assert_match "4,000.00 QAR", response.body # after expenses

    get sales_report_path(format: :xlsx)
    assert_response :success
    assert_equal "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet", response.media_type
    assert response.body.start_with?("PK")

    delete session_path
    sign_in User.create!(email_address: "staff2@test.qa", password: "secret123", role: "staff", name: "Ali", store: @store)
    get sales_report_path
    assert_no_match "Gross profit", response.body
  end

  test "settings keep the Arabic shop name for the invoice" do
    patch store_path(@store), params: { store: { name_ar: "لورانس", invoice_terms: "No refunds after 7 days" } }
    assert_equal "لورانس", @store.reload.name_ar
  end

  test "jewelry invoice shows gold and diamond columns" do
    post purchases_path, params: { purchase: { series: "LJ-J", payment_method: "cash", new_customer_name: "Seller",
      items_attributes: { "0" => { jewelry_type: "Ring", karat: "18K", weight_grams: "6.2", diamond_carat: "1", diamond_clarity: "vs1", diamond_color: "g", location: "2B" } } } }
    ring = Item.find_by!(jewelry_type: "Ring")
    assert_equal "1.00 ct · G · VS1", ring.diamond_summary
    post sales_path, params: { sale: { item_id: ring.id, new_customer_name: "Buyer", price: "18500", payment_method: "cash" } }
    get invoice_sale_path(Sale.last)
    %w[الذهب الألماس النقاء Purity 6.20 VS1 18,500.00].each { |t| assert_match t, response.body }
  end
end
