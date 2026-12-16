class PurchasesController < ApplicationController
  include PicksCustomer
  include PicksWhereabouts

  def index
    @purchases = Purchase.includes(:supplier, :items).order(created_at: :desc).limit(200)
  end

  def show
    @purchase = Purchase.includes(items: { photos_attachments: :blob }).find(params[:id])
  end

  def new
    @purchase = Purchase.new(purchased_on: Date.current, supplier_id: params[:supplier_id], series: params[:series])
    @purchase.items.build
  end

  def create
    @purchase = Purchase.new(purchase_params.merge(user: current_user))
    @purchase.assign_attributes(picked_whereabouts(params.dig(:purchase, :whereabouts)))
    @purchase.supplier = current_store.code_series.find_by(code: @purchase.series)&.supplier || pick_customer(params[:purchase])

    if @purchase.supplier.nil? || @purchase.series.blank?
      @purchase.errors.add(:base, "Pick the code series") if @purchase.series.blank?
      @purchase.errors.add(:base, "Pick who the stock comes from, or type their name to add them") if @purchase.supplier.nil?
      @purchase.items.build if @purchase.items.empty?
      return render :new, status: :unprocessable_entity
    end

    saved = Purchase.transaction do
      @purchase.supplier.save! if @purchase.supplier.new_record?
      @purchase.save || raise(ActiveRecord::Rollback)
    end

    if saved
      redirect_to(@purchase.items.one? ? @purchase.items.first : @purchase, notice: "Bought #{@purchase.items.size} #{"item".pluralize(@purchase.items.size)}. #{@purchase.number} saved.")
    else
      @purchase.items.build if @purchase.items.empty?
      render :new, status: :unprocessable_entity
    end
  end

  private

  def purchase_params
    params.require(:purchase).permit(:purchased_on, :payment_method, :notes, :series, :receipt_number,
      items_attributes: [ :brand, :model, :reference_number, :serial_number, :year, :condition, :box, :papers,
                          :jewelry_type, :karat, :weight_grams, :stones, :diamond_carat, :diamond_clarity, :diamond_color, :supplier_ref, :location,
                          :cost_price, :asking_price, :notes, { photos: [] } ])
  end
end
