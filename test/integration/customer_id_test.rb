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
end
