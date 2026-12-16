# Ammar's second shop, so logins can be tied to it. Its details and code series
# are filled in under Shop settings. Never blocks a deploy.
class AddSrJewelleryShop < ActiveRecord::Migration[8.1]
  def up
    return if Store.unscoped.count != 1 || Store.unscoped.where("name ILIKE ?", "SR %").exists?
    Store.create!(name: "SR Jewellery", invoice_prefix: "SR")
  rescue => e
    say "SR Jewellery not added: #{e.message}"
  end

  def down; end
end
