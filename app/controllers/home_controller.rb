class HomeController < ApplicationController
  def index
    today = Date.current
    @sales_today = Sale.where(sold_on: today).where.not(status: "cancelled")
    @sales_month_total = Sale.where(sold_on: today.all_month).where.not(status: "cancelled").sum(:total)
    @in_stock_count = Watch.in_stock.count
    @stock_value = Watch.in_stock.sum(:cost_price)
    @unpaid_count = Sale.where(status: %w[unpaid partial]).count
    @recent_sales = Sale.includes(:customer, :watches).order(created_at: :desc).limit(5)
    @recent_watches = Watch.with_attached_photos.order(created_at: :desc).limit(6)
  end
end
