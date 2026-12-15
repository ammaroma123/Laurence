# Old address for settings: each store now has its own.
class SettingsController < ApplicationController
  before_action :require_owner!

  def edit = redirect_to(edit_store_path(current_store))
end
