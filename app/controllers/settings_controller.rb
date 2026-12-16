# Old address for settings: each store now has its own.
class SettingsController < ApplicationController
  def edit = redirect_to(edit_store_path(current_store))
end
