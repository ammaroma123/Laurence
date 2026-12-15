class MovementsController < ApplicationController
  def index
    @month = (Date.parse("#{params[:month]}-01") rescue Date.current.beginning_of_month)
    @open = Movement.open.includes(:item, :taken_by, :sale).recent
    @movements = Movement.where(taken_on: @month.all_month).includes(:item, :taken_by, :checked_by, :sale).order(:taken_on, :created_at)
  end
end
