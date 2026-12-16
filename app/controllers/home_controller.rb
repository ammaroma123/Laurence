class HomeController < ApplicationController
  def index
    today = Date.current
    @sales_today = Sale.where(sold_on: today).where.not(status: "cancelled")
    @sales_month_total = Sale.where(sold_on: today.all_month).where.not(status: "cancelled").sum(:total)
    @in_stock_count = Item.available.count
    @open_movements = Movement.open.count
    @today_sheet = CountSheet.find_by(counted_on: today)
    @unpaid_count = Sale.where(status: %w[unpaid partial]).count
    @bank_count = Sale.where(status: "bank").count
    @recent_sales = Sale.includes(:customer, :items).order(created_at: :desc).limit(5)
    @recent_items = Item.includes(:supplier, :sale_items, store: :branches).with_attached_photos.order(created_at: :desc).limit(6)
  end
end
