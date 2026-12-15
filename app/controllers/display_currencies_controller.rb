# The QAR / USD switch at the top of the menu.
class DisplayCurrenciesController < ApplicationController
  def update
    session[:display_currency] = params[:currency].presence_in(%w[QAR USD]) || "QAR"
    redirect_back_or_to root_path
  end
end
