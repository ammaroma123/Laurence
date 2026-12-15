class SalesController < ApplicationController
  include PicksCustomer

  def index
    @sales = Sale.includes(:customer, :watches).order(created_at: :desc)
    @sales = @sales.where(status: params[:status]) if params[:status].present?
    @sales = @sales.joins(:customer).where("sales.number ILIKE :q OR customers.name ILIKE :q", q: "%#{Sale.sanitize_sql_like(params[:q])}%") if params[:q].present?
    @sales = @sales.limit(200)
  end

  def show
    @sale = Sale.includes(:customer, :payments, sale_items: { watch: [ :supplier, { photos_attachments: :blob } ] }).find(params[:id])
  end

  def new
    @sale = Sale.new(sold_on: Date.current, customer_id: params[:customer_id])
    @watch = Watch.find_by(id: params[:watch_id])
  end

  def create
    form = params.require(:sale)
    @watch = Watch.find_by(id: form[:watch_id])
    @sale = Sale.new(form.permit(:sold_on, :payment_method, :notes).merge(user: current_user))
    customer = pick_customer(form)
    price = form[:price].presence&.to_d
    paid = form[:amount_paid].presence&.to_d

    @sale.errors.add(:base, "Pick the watch you are selling") unless @watch
    @sale.errors.add(:base, "Pick the buyer, or type their name to add them") unless customer
    @sale.errors.add(:base, "Enter the selling price") unless price
    @sale.errors.add(:base, "#{@watch.code} is already sold") if @watch&.sold?
    return render(:new, status: :unprocessable_entity) if @sale.errors.any?

    Sale.transaction do
      customer.save! if customer.new_record?
      @sale.customer = customer
      @sale.total = price
      @sale.sale_items.build(watch: @watch, price: price)
      @sale.save!
      @watch.update!(status: "sold")
      @sale.payments.create!(amount: [ paid, price ].min, method: @sale.payment_method) if paid&.positive?
    end
    @sale.refresh_status!

    redirect_to @sale, notice: "Sold! Invoice #{@sale.number} is ready."
  rescue ActiveRecord::RecordInvalid => e
    @sale.errors.add(:base, e.record.errors.full_messages.to_sentence)
    render :new, status: :unprocessable_entity
  end

  def cancel
    sale = Sale.find(params[:id])
    sale.cancel!
    redirect_to sale, notice: "Invoice cancelled and the watch is back in stock."
  end
end
