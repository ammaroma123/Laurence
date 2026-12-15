class UsersController < ApplicationController
  before_action :require_owner!
  before_action :set_user, only: %i[edit update]

  def index = @users = User.order(:created_at)
  def new = @user = User.new

  def create
    @user = User.new(user_params)
    @user.role = chosen_role || "staff"
    if @user.save
      redirect_to users_path, notice: "User added."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit; end

  def update
    attrs = user_params
    attrs = attrs.except(:password) if attrs[:password].blank?
    @user.role = chosen_role if chosen_role
    if @user.update(attrs)
      redirect_to users_path, notice: "User updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def set_user = @user = User.find(params[:id])
  def user_params = params.require(:user).permit(:name, :email_address, :password, :store_id)
  def chosen_role = params.dig(:user, :role).presence_in(User.roles.keys)
end
