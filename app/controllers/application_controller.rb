class ApplicationController < ActionController::Base
  include Authentication
  allow_browser versions: :modern

  helper_method :current_user, :current_store
  before_action :set_current_store

  private

  def current_user = Current.session&.user
  def current_store = Current.store

  # The store you are working in. Staff are fixed to theirs; the owner switches.
  def set_current_store
    return unless current_user
    stores = current_user.stores
    Current.store = stores.find_by(id: session[:store_id]) || stores.first
  end

  def require_owner!
    redirect_to root_path, alert: "Only the owner can do that." unless current_user&.owner?
  end
end
