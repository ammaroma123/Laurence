class ApplicationController < ActionController::Base
  include Authentication
  allow_browser versions: :modern

  helper_method :current_user

  private

  def current_user = Current.session&.user

  def require_owner!
    redirect_to root_path, alert: "Only the owner can do that." unless current_user&.owner?
  end
end
