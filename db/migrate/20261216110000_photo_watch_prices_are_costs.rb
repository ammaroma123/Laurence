# Ammar (2026-12-16): the amounts on his five watches are what they cost him;
# the selling price is decided on the invoice.
class PhotoWatchPricesAreCosts < ActiveRecord::Migration[8.1]
  def up
    say "Moved #{SampleData.photo_prices_to_cost!} photo watches to cost" unless Rails.env.test?
  rescue StandardError => e
    say "Skipped: #{e.message}"
  end

  def down; end
end
