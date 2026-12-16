# Logins: the main admin makes one for each person, picks what kind it is and
# which shop it belongs to, and sets or changes its password.
class UsersController < ApplicationController
  before_action :set_user, only: %i[edit update]

  def index = @users = User.includes(:store).order(:created_at).group_by(&:role)
  def new = @user = User.new(role: params[:role].presence_in(User.roles.keys) || "staff", store: current_store)

  def create
    @user = User.new(user_params)
    if @user.save
      redirect_to users_path, notice: "Login for #{@user.display_name} is ready. Give them the login name and the password you just set."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit; end

  def update
    attrs = user_params
    attrs = attrs.except(:password) if attrs[:password].blank?
    # You can't lock yourself out or take away your own admin rights.
    attrs = attrs.except(:role, :active, :store_id) if @user == current_user
    if @user.update(attrs)
      @user.sessions.destroy_all if !@user.active? || (attrs[:password].present? && @user != current_user)
      redirect_to users_path, notice: attrs[:password].present? ? "Saved. #{@user.display_name} has a new password." : "Saved."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def set_user = @user = User.find(params[:id])
  def user_params = params.require(:user).permit(:name, :email_address, :password, :role, :store_id, :active)
end
