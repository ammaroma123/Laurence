# Supplier Stock Cards (manual form 4): one card per supplier.
class SuppliersController < ApplicationController
  def index
    ids = Item.where.not(supplier_id: nil).distinct.pluck(:supplier_id)
    @suppliers = Customer.where(id: ids).or(Customer.where(id: current_store.suppliers.select(:id))).order(:name)
    @stats = Item.where(supplier_id: @suppliers.select(:id)).group(:supplier_id, :status).count
  end

  def show
    @supplier = Customer.find(params[:id])
    @items = @supplier.supplied_items.includes(:sale_items, :movements).order(:series, :series_number, :created_at)
    @groups = @items.group_by { |i| i.jewelry? ? "jewelry" : "watch" }
    exits = Movement.where(item_id: @items.map(&:id), reason: %w[S RS]).where.not(closed_on: nil).group(:item_id).maximum(:closed_on)
    sale_dates = SaleItem.joins(:sale).where(item_id: @items.map(&:id)).where.not(sales: { status: "cancelled" }).group(:item_id).maximum("sales.sold_on")
    @date_out = @items.to_h { |i| [ i.id, (i.sold? ? sale_dates[i.id] : nil) || (i.returned_to_supplier? ? exits[i.id] : nil) ] }
    @totals = {
      in: @items.size,
      sold: @items.count(&:sold?),
      returned: @items.count(&:returned_to_supplier?),
      in_stock: @items.count { |i| !i.sold? && !i.returned_to_supplier? },
      cost_in_stock: @items.reject { |i| i.sold? || i.returned_to_supplier? }.sum(&:cost_price)
    }
  end
end
