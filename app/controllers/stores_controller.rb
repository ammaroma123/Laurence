# The owner's list of stores: add a store, switch between them, and edit each
# store's details, branches and code series.
class StoresController < ApplicationController
  before_action :require_owner!, except: :switch
  before_action :set_store, only: %i[edit update]

  def index
    @stores = Store.ordered.includes(:branches, :code_series)
    @counts = Item.all_stores.available.group(:store_id).count
  end

  def new = @store = Store.new(invoice_prefix: nil)

  def create
    @store = Store.new(store_params)
    if @store.save
      session[:store_id] = @store.id
      redirect_to edit_store_path(@store), notice: "#{@store.name} added. Now add its cities and code series."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit; end

  def update
    if @store.update(store_params)
      redirect_to edit_store_path(@store), notice: "Saved."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def switch
    store = current_user.stores.find(params[:id])
    session[:store_id] = store.id
    redirect_to root_path, notice: "Now working in #{store.name}."
  end

  private

  def set_store = @store = Store.find(params[:id])

  def store_params
    params.require(:store).permit(:name, :name_ar, :accent, :address, :address_ar, :phone, :invoice_terms, :invoice_terms_ar,
                                  :invoice_prefix, :uses_shelf_map, :cr_number, :po_box, :brand_color, :max_invoice_items, :logo, :remove_logo,
                                  branches_attributes: %i[id name currency rate_to_qar position _destroy])
  end
end
