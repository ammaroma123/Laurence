require "test_helper"

class CustomerIdTest < ActionDispatch::IntegrationTest
  setup { sign_in }

  test "customer keeps several ID copies, photo and PDF, with type, number and expiry" do
    post customers_path, params: { customer: { name: "Fatima", id_type: "Passport", national_id: "P123", id_expires_on: "2020-01-01",
                                               id_documents: [ fixture_file_upload("watch.jpg", "image/jpeg"),
                                                               fixture_file_upload("id.pdf", "application/pdf") ] } }
    c = Customer.last
    assert_redirected_to customer_path(c)
    assert_equal 2, c.id_documents.count
    assert c.id_expired?
    get customer_path(c)
    assert_match "ID / passport copy", response.body
    assert_match "Expired", response.body

    delete remove_document_customer_path(c, c.id_documents.first)
    assert_equal 1, c.reload.id_documents.count
  end

  test "other file types are refused" do
    post customers_path, params: { customer: { name: "X", id_documents: [ fixture_file_upload("id.txt", "text/plain") ] } }
    assert_response :unprocessable_entity
  end

  test "new buyer's ID and ID photo are saved from the sale page" do
    post purchases_path, params: { purchase: { series: "LJ-W-SR", payment_method: "cash",
                                               items_attributes: { "0" => { brand: "Rolex", model: "Idtest", location: "2B" } } } }
    get new_sale_path(item_id: Item.find_by!(model: "Idtest").id)
    assert_select "input[name='sale[new_customer_national_id]']"
    assert_select "input[type=file][name='sale[new_customer_id_documents][]']"
    post sales_path, params: { sale: { item_id: Item.find_by!(model: "Idtest").id, new_customer_name: "Walk In", new_customer_phone: "44556677",
                                       new_customer_id_type: "QID", new_customer_national_id: "28800012345", price: "45000", payment_method: "cash",
                                       new_customer_id_documents: [ fixture_file_upload(Rails.root.join("db/sample_photos/rolex-yacht-master.jpg"), "image/jpeg") ] } }
    buyer = Customer.find_by!(name: "Walk In")
    assert_equal [ "QID", "28800012345" ], [ buyer.id_type, buyer.national_id ]
    assert buyer.id_documents.attached?
    get invoice_sale_path(Sale.last)
    assert_match "QID 28800012345", response.body
  end
end
