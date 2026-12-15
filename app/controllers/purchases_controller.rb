class PurchasesController < ApplicationController
  include PicksCustomer

  def index
    @purchases = Purchase.includes(:supplier, :watches).order(created_at: :desc).limit(200)
  end

  def show
    @purchase = Purchase.includes(watches: { photos_attachments: :blob }).find(params[:id])
  end

  def new
    @purchase = Purchase.new(purchased_on: Date.current, supplier_id: params[:supplier_id])
    @purchase.watches.build
  end

  def create
    @purchase = Purchase.new(purchase_params.merge(user: current_user))
    @purchase.supplier = pick_customer(params[:purchase])

    if @purchase.supplier.nil?
      @purchase.errors.add(:base, "Pick who you are buying from, or type their name to add them")
      @purchase.watches.build if @purchase.watches.empty?
      return render :new, status: :unprocessable_entity
    end

    saved = Purchase.transaction do
      @purchase.supplier.save! if @purchase.supplier.new_record?
      @purchase.save || raise(ActiveRecord::Rollback)
    end

    if saved
      redirect_to(@purchase.watches.one? ? @purchase.watches.first : @purchase, notice: "Bought #{@purchase.watches.size} watch(es). #{@purchase.number} saved.")
    else
      @purchase.watches.build if @purchase.watches.empty?
      render :new, status: :unprocessable_entity
    end
  end

  private

  def purchase_params
    params.require(:purchase).permit(:purchased_on, :payment_method, :notes,
      watches_attributes: [ :brand, :model, :reference_number, :serial_number, :year, :condition, :box, :papers,
                            :cost_price, :asking_price, :notes, { photos: [] } ])
  end
end
