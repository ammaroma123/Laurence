# One time: Ammar asked (2026-12-16) for 50 sample customers, 50 watches and
# 10 jewelry pieces to try the system with. `bin/rails sample:clear` removes them.
class LoadSampleData < ActiveRecord::Migration[8.1]
  def up
    say SampleData.load! unless Rails.env.test?
  rescue StandardError => e
    say "Sample data skipped: #{e.message}" # never block an update over sample data
  end

  def down
    SampleData.clear!
  end
end
