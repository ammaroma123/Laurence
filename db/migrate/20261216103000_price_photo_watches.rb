# Ammar asked (2026-12-16) for average market prices on his five photo watches.
class PricePhotoWatches < ActiveRecord::Migration[8.1]
  def up
    say "Priced #{SampleData.price_photo_watches!} photo watches" unless Rails.env.test?
  rescue StandardError => e
    say "Pricing skipped: #{e.message}"
  end

  def down; end
end
