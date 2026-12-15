# Shared by Buy and Sell: either an existing customer was picked from the
# search box, or a new name + phone was typed and we create them on the spot.
module PicksCustomer
  extend ActiveSupport::Concern

  private

  def pick_customer(form)
    return Customer.find_by(id: form[:customer_id]) if form[:customer_id].present?

    name = form[:new_customer_name].to_s.strip
    return nil if name.blank?

    phone = form[:new_customer_phone].to_s.gsub(/[^\d+]/, "")
    existing = Customer.find_by(phone: phone) if phone.present?
    existing || Customer.new(name: name, phone: phone)
  end
end
