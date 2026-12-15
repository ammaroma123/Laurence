class CustomersController < ApplicationController
  before_action :set_customer, only: %i[show edit update destroy]

  def index
    @customers = Customer.search(params[:q]).order(:name).limit(200)
  end

  def lookup
    customers = Customer.search(params[:q]).order(updated_at: :desc).limit(8)
    render json: customers.map { |c| { id: c.id, name: c.name, phone: c.phone, label: c.label } }
  end

  def show
    @supplied = @customer.supplied_items.with_attached_photos.order(created_at: :desc)
    @sales = @customer.sales.includes(:items, :payments).order(sold_on: :desc)
    @purchases = @customer.purchases.includes(:items).order(purchased_on: :desc)
    active_sales = @sales.reject(&:cancelled?)
    @total_sold_to = active_sales.sum(&:total)
    @total_bought_from = @purchases.sum(&:total)
    @balance_owed = active_sales.sum(&:balance_due)
    @history = (@purchases.map { |p| { date: p.purchased_on, kind: :purchase, record: p } } +
                @sales.map { |s| { date: s.sold_on, kind: :sale, record: s } }).sort_by { |h| [ h[:date], h[:record].created_at ] }.reverse
  end

  def new
    @customer = Customer.new
  end

  def create
    @customer = Customer.new(customer_params)
    if @customer.save
      redirect_to(params[:return_to].presence || @customer, notice: "Customer added.")
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit; end

  def update
    if @customer.update(customer_params)
      redirect_to @customer, notice: "Customer updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    if @customer.destroy
      redirect_to customers_path, notice: "Customer deleted."
    else
      redirect_to @customer, alert: "This customer has items or invoices, so they can't be deleted."
    end
  end

  private

  def set_customer = @customer = Customer.find(params[:id])

  public

  # Remove one ID copy (for a wrong or blurry photo).
  def remove_document
    customer = Customer.find(params[:id])
    customer.id_documents.find(params[:document_id]).purge
    redirect_to edit_customer_path(customer), notice: "ID copy removed."
  end

  private

  def customer_params
    params.require(:customer).permit(:name, :phone, :email, :national_id, :address, :notes, :id_type, :id_expires_on, id_documents: [])
  end
end
