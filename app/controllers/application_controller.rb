class ApplicationController < ActionController::Base
  include Authentication
  allow_browser versions: :modern

  helper_method :current_user, :current_store
  before_action :set_current_store
  before_action :check_access

  private

  def current_user = Current.session&.user
  def current_store = Current.store

  # The store you are working in. Staff are fixed to theirs; the owner switches.
  def set_current_store
    return unless current_user
    stores = current_user.stores
    Current.store = stores.find_by(id: session[:store_id]) || stores.first
  end

  # Every page and action is checked against the access table (app/models/access.rb).
  def check_access
    return unless current_user
    return if current_user.may?(Access.permission_for(controller_name, action_name))
    respond_to do |format|
      format.html { redirect_to (controller_name == "home" ? new_session_path : root_path), alert: "Your login can't open that. Ask the main admin if you need it." }
      format.any { head :forbidden }
    end
  end
end
