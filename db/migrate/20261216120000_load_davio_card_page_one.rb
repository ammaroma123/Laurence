# Ammar asked (2026-12-16) to put his Davio supplier stock card (page 1) on the system.
class LoadDavioCardPageOne < ActiveRecord::Migration[8.1]
  def up
    say DavioCard.load! unless Rails.env.test?
  rescue StandardError => e
    say "Davio card skipped: #{e.message}" # never block an update over this
  end

  def down; end
end
