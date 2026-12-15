class SaleReturnsController < ApplicationController
  def index
    @returns = SaleReturn.includes(:sale, :items, sale: :customer).order(created_at: :desc).limit(200)
  end

  def show
    @return = SaleReturn.includes(sale: :customer, return_items: :item).find(params[:id])
  end

  def new
    @sale = Sale.find(params[:sale_id])
    @return = @sale.sale_returns.new(returned_on: Date.current)
  end

  def create
    @sale = Sale.find(params[:sale_id])
    form = params.require(:sale_return)
    @return = @sale.sale_returns.new(form.permit(:returned_on, :reason, :refund_amount, :refund_method).merge(user: current_user))
    chosen = form.fetch(:items, {}).to_unsafe_h.select { |_, v| v[:selected] == "1" }
    returnable = @sale.returnable_sale_items.index_by { |si| si.item_id.to_s }
    chosen.each do |item_id, v|
      si = returnable[item_id] or next
      @return.return_items.build(item: si.item, price: si.price, back_to_location: v[:back_to_location].to_s.strip.upcase)
    end
    if @return.save
      redirect_to @return, notice: "Return #{@return.number} saved. The items are back in stock."
    else
      render :new, status: :unprocessable_entity
    end
  end
end
