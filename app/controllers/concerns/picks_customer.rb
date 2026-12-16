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
    customer = existing || Customer.new(name: name, phone: phone)
    # ID or passport typed on the same screen (kept for an existing customer only where theirs is empty).
    customer.id_type = form[:new_customer_id_type] if form[:new_customer_id_type].present? && customer.id_type.blank?
    customer.national_id = form[:new_customer_national_id].to_s.strip if form[:new_customer_national_id].present? && customer.national_id.blank?
    files = Array(form[:new_customer_id_documents]).reject(&:blank?)
    customer.id_documents.attach(files) if files.any?
    customer.save if customer.persisted? && customer.changed?
    customer
  end
end
