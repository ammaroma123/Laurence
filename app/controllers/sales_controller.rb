class SalesController < ApplicationController
  include PicksCustomer

  def index
    @sales = Sale.includes(:customer, :items, :payments).order(created_at: :desc)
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
    render layout: "print"
  end

  def new
    @sale = Sale.new(sold_on: Date.current, customer_id: params[:customer_id])
    @items = Item.where(id: [ params[:item_id], *Array(params[:item_ids]) ].compact_blank).to_a
    @prices = {}
  end

  # One more piece for the sale that is being typed in (added without reloading the page).
  def item_row
    item = Item.available.find(params[:item_id])
    render partial: "sales/item_row", locals: { item: item, price: nil }
  end

  def create
    form = params.require(:sale)
    ids = (Array(form[:item_ids]).presence || [ form[:item_id] ]).compact_blank.map(&:to_i).uniq
    @items = Item.where(id: ids).sort_by { |i| ids.index(i.id) }
    @prices = form[:prices].present? ? form[:prices].to_unsafe_h : { form[:item_id].to_s => form[:price] }
    prices = @items.to_h { |i| [ i.id, @prices[i.id.to_s].to_s.delete(",").presence&.to_d ] }
    @sale = Sale.new(form.permit(:sold_on, :payment_method, :notes).merge(user: current_user))
    customer = pick_customer(form)
    subtotal = prices.values.compact.sum
    discount = form[:discount].presence&.to_d || 0
    paid = form[:amount_paid].presence&.to_d

    @sale.errors.add(:base, "Pick the item you are selling") if @items.empty?
    @sale.errors.add(:base, "Pick the buyer, or type their name to add them") unless customer
    @items.each do |item|
      @sale.errors.add(:base, "Enter the selling price for #{item.code}") unless prices[item.id]
      @sale.errors.add(:base, "#{item.code} is already sold") if item.sold?
    end
    @sale.errors.add(:base, "The discount can't be more than the price") if @items.any? && prices.values.all? && (discount.negative? || discount > subtotal)
    return render(:new, status: :unprocessable_entity) if @sale.errors.any?

    sales = []
    Sale.transaction do
      customer.save! if customer.new_record?
      groups = @items.each_slice(Current.store.max_invoice_items).to_a
      left_to_pay = paid.to_d
      discount_left = discount
      groups.each_with_index do |group, n|
        sale = n.zero? ? @sale : Sale.new(@sale.attributes.slice("sold_on", "payment_method", "notes", "user_id"))
        group_total = group.sum { |item| prices[item.id] }
        # The discount is shared by value; the last invoice takes what is left, so it adds up exactly.
        part = n == groups.size - 1 ? discount_left : (subtotal.zero? ? 0 : (discount * group_total / subtotal).round(0))
        discount_left -= part
        sale.customer = customer
        sale.discount = part
        sale.total = group_total - part
        sale.group_number = sales.first.number if n.positive?
        group.each { |item| sale.sale_items.build(item: item, price: prices[item.id]) }
        sale.save!
        sales << sale
        group.each do |item|
          item.movements.create!(reason: "S", sale: sale, from_location: item.location, taken_by: current_user, taken_on: sale.sold_on,
                                 details: "#{sale.number} · #{customer.name}#{" · #{customer.phone}" if customer.phone}")
          item.update!(status: "sold", location: nil)
        end
        # Money paid now fills the first invoice, then the next.
        pay = [ left_to_pay, sale.total ].min
        sale.payments.create!(amount: pay, method: sale.payment_method) if pay.positive?
        left_to_pay -= pay
      end
      sales.first.update!(group_number: sales.first.number) if sales.size > 1
    end
    sales.each(&:refresh_status!)

    notice = sales.one? ? "Sold! Invoice #{@sale.number} is ready." :
             "Sold! #{@items.size} pieces are more than one invoice holds, so #{sales.size} invoices were made: #{sales.map(&:number).to_sentence}."
    redirect_to @sale, notice: notice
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
