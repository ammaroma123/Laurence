require "test_helper"

class AccessTest < ActionDispatch::IntegrationTest
  setup do
    @admin = sign_in
    @other = Store.create!(name: "SR Jewellery", invoice_prefix: "SR")
    post purchases_path, params: { purchase: { series: "LJ-W-SR", payment_method: "cash", purchased_on: Date.current,
                                               items_attributes: { "0" => { brand: "Omega", model: "Speedmaster", cost_price: "15000", location: "2B" } } } }
    @item = Item.last
  end

  def login(role, store: nil, name: role)
    User.create!(name: name, email_address: name, password: "secret123", role: role, store: store)
    delete session_path
    post session_path, params: { email_address: name, password: "secret123" }
    assert_redirected_to root_url
  end

  def refused(method, path, **args)
    send(method, path, **args)
    assert_redirected_to root_path, "#{method} #{path} should be refused"
  end

  test "the main admin makes a login with a plain name and can switch it off" do
    get users_path
    assert_match "Main admin", response.body
    post users_path, params: { user: { name: "Mohamed", email_address: "Mohamed", password: "watch123", role: "staff", store_id: @store.id } }
    assert_redirected_to users_path
    user = User.find_by!(email_address: "mohamed")
    assert user.staff?
    assert_not_includes response.body, "watch123"

    patch user_path(user), params: { user: { active: "0" } }
    delete session_path
    post session_path, params: { email_address: "mohamed", password: "watch123" }
    assert_redirected_to new_session_path
  end

  test "the admin can't take away their own rights" do
    patch user_path(@admin), params: { user: { role: "staff", active: "0", store_id: @store.id } }
    assert @admin.reload.admin?
    assert @admin.active?
  end

  test "a shop employee sells in their own shop and nothing more" do
    login "staff", store: @store
    get root_path
    assert_response :success
    assert_select "a", text: "Sell"
    %w[Logins Shops Stores Expenses Supplier\ cards Stock\ in Add\ stock].each { |t| assert_select "a", text: t, count: 0 }
    assert_no_match "Switch shop", response.body

    get item_path(@item)
    assert_response :success
    assert_no_match "15,000", response.body
    assert_no_match "Edit details and photos", response.body
    get items_path
    assert_select "th", text: "Cost", count: 0

    post sales_path, params: { sale: { item_id: @item.id, new_customer_name: "Khalid", price: "20000", payment_method: "cash" } }
    sale = Sale.last
    assert_redirected_to sale_path(sale)
    follow_redirect!
    assert_no_match "Cancel invoice", response.body
    assert_no_match "Return items", response.body

    refused :get, new_purchase_path
    refused :get, edit_item_path(@item)
    refused :post, cancel_sale_path(sale)
    refused :get, new_sale_sale_return_path(sale)
    refused :get, sales_report_path
    refused :get, expenses_path
    refused :get, suppliers_path
    refused :get, stock_where_path
    refused :get, users_path
    refused :get, edit_store_path(@store)
    refused :post, item_item_costs_path(@item), params: { item_cost: { description: "x", amount: "1" } }
    assert sale.reload.unpaid?

    # The other shop does not exist for them.
    post switch_store_path(@other)
    assert_response :not_found
    get root_path
    assert_no_match "SR Jewellery", response.body
  end

  test "the owner does everything except logins and settings" do
    login "owner"
    get root_path
    assert_match "Switch shop", response.body
    assert_select "a", text: "Logins", count: 0
    get item_path(@item)
    assert_match "15,000", response.body
    get new_purchase_path
    assert_response :success
    get sales_report_path
    assert_response :success
    get stores_path
    assert_response :success
    refused :get, users_path
    refused :get, edit_store_path(@store)
    refused :post, branches_path, params: { branch: { name: "Dubai", currency: "AED" } }
  end

  test "the accountant sees the money and the costs but cannot sell or change stock" do
    login "accountant"
    get root_path
    assert_response :success
    assert_select "a", text: "Sell", count: 0
    assert_select "a", text: "Sales report"
    assert_match "Switch shop", response.body
    get item_path(@item)
    assert_match "15,000", response.body
    assert_no_match "Add cost", response.body
    [ sales_path, sales_report_path, expenses_path, new_expense_path, suppliers_path, purchases_path, sale_returns_path, stock_where_path, customers_path ].each do |path|
      get path
      assert_response :success, path
    end
    post expenses_path, params: { expense: { description: "Rent", amount: "100", spent_on: Date.current, category: Expense::CATEGORIES.first } }
    assert_response :redirect
    assert_not_equal root_url, response.location

    refused :get, new_sale_path
    refused :post, sales_path, params: { sale: { item_id: @item.id, new_customer_name: "K", price: "1", payment_method: "cash" } }
    refused :get, new_purchase_path
    refused :get, edit_item_path(@item)
    refused :get, new_customer_path
    refused :get, users_path
    assert @item.reload.in_stock?
  end

  test "an accountant tied to one shop stays in it" do
    login "accountant", store: @store
    get root_path
    assert_no_match "Switch shop", response.body
    post switch_store_path(@other)
    assert_response :not_found
  end
end
