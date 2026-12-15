class SalesController < ApplicationController
  include PicksCustomer

  def index
    @sales = Sale.includes(:customer, :items).order(created_at: :desc)
    @sales = @sales.where(status: params[:status]) if params[:status].present?
    @sales = @sales.joins(:customer).where("sales.number ILIKE :q OR customers.name ILIKE :q", q: "%#{Sale.sanitize_sql_like(params[:q])}%") if params[:q].present?
    @sales = @sales.limit(200)
  end

  def show
    @sale = Sale.includes(:customer, :payments, :sale_returns, sale_items: { item: [ :supplier, { photos_attachments: :blob } ] }).find(params[:id])
  end

  # Printable bilingual (English / Arabic) invoice. Print it or save it as PDF from the browser.
  def invoice
    @sale = Sale.includes(:customer, :payments, :sale_returns, sale_items: :item).find(params[:id])
    @setting = Setting.current
    render layout: "print"
  end

  def new
    @sale = Sale.new(sold_on: Date.current, customer_id: params[:customer_id])
    @item = Item.find_by(id: params[:item_id])
  end

  def create
    form = params.require(:sale)
    @item = Item.find_by(id: form[:item_id])
    @sale = Sale.new(form.permit(:sold_on, :payment_method, :notes).merge(user: current_user))
    customer = pick_customer(form)
    price = form[:price].presence&.to_d
    discount = form[:discount].presence&.to_d || 0
    paid = form[:amount_paid].presence&.to_d

    @sale.errors.add(:base, "Pick the item you are selling") unless @item
    @sale.errors.add(:base, "Pick the buyer, or type their name to add them") unless customer
    @sale.errors.add(:base, "Enter the selling price") unless price
    @sale.errors.add(:base, "#{@item.code} is already sold") if @item&.sold?
    @sale.errors.add(:base, "The discount can't be more than the price") if price && (discount.negative? || discount > price)
    return render(:new, status: :unprocessable_entity) if @sale.errors.any?

    Sale.transaction do
      customer.save! if customer.new_record?
      @sale.customer = customer
      @sale.discount = discount
      @sale.total = price - discount
      @sale.sale_items.build(item: @item, price: price)
      @sale.save!
      @item.movements.create!(reason: "S", sale: @sale, from_location: @item.location, taken_by: current_user, taken_on: @sale.sold_on,
                              details: "#{@sale.number} · #{customer.name}#{" · #{customer.phone}" if customer.phone}")
      @item.update!(status: "sold", location: nil)
      @sale.payments.create!(amount: [ paid, @sale.total ].min, method: @sale.payment_method) if paid&.positive?
    end
    @sale.refresh_status!

    redirect_to @sale, notice: "Sold! Invoice #{@sale.number} is ready."
  rescue ActiveRecord::RecordInvalid => e
    @sale.errors.add(:base, e.record.errors.full_messages.to_sentence)
    render :new, status: :unprocessable_entity
  end

  def cancel
    sale = Sale.find(params[:id])
    if sale.cancel!(user: current_user)
      redirect_to sale, notice: "Invoice cancelled. The item is back in stock at its old spot."
    else
      redirect_to sale, alert: "This invoice has a return, so it can't be cancelled."
    end
  end
end
