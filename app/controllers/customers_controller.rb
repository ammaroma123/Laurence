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
    @supplied = @customer.supplied_watches.with_attached_photos.order(created_at: :desc)
    @sales = @customer.sales.includes(:watches).order(sold_on: :desc)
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
      redirect_to @customer, alert: "This customer has watches or invoices, so they can't be deleted."
    end
  end

  private

  def set_customer = @customer = Customer.find(params[:id])

  def customer_params
    params.require(:customer).permit(:name, :phone, :email, :national_id, :address, :notes, :id_photo)
  end
end
