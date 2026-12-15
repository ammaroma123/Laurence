class SettingsController < ApplicationController
  before_action :require_owner!

  def edit = @setting = Setting.current

  def update
    @setting = Setting.current
    if @setting.update(params.require(:setting).permit(:shop_name, :accent, :address, :phone, :shop_name_ar, :address_ar, :invoice_terms, :invoice_terms_ar))
      redirect_to edit_settings_path, notice: "Settings saved."
    else
      render :edit, status: :unprocessable_entity
    end
  end
end
