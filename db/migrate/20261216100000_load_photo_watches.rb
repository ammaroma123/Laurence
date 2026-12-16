# One time: Ammar asked (2026-12-16) for 5 watches with his photos and 5 test
# customers on the live system. `bin/rails sample:clear` removes them too.
class LoadPhotoWatches < ActiveRecord::Migration[8.1]
  def up
    say SampleData.load_photo_batch! unless Rails.env.test?
  rescue StandardError => e
    say "Photo watches skipped: #{e.message}" # never block an update over sample data
  end

  def down; end
end
