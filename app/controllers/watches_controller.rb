class WatchesController < ApplicationController
  before_action :set_watch, only: %i[show edit update destroy]

  def index
    @status = params[:status].presence_in(Watch::STATUSES)
    @show_all = params[:view] == "all"
    @watches = Watch.search(params[:q]).includes(:supplier).with_attached_photos.order(created_at: :desc)
    @watches = @watches.where(status: %w[in_stock reserved]) unless @show_all || @status
    @watches = @watches.where(status: @status) if @status
    @available_count = Watch.where(status: %w[in_stock reserved]).count
    @all_count = Watch.count
    @watches = @watches.limit(200)
  end

  # JSON search used by the Sell screen. Only watches that can still be sold.
  def lookup
    watches = Watch.search(params[:q]).where(status: %w[in_stock reserved]).includes(:supplier).with_attached_photos.order(created_at: :desc).limit(12)
    render json: watches.map { |w| watch_json(w) }
  end

  def show; end

  def new
    redirect_to new_purchase_path
  end

  def edit; end

  def update
    @watch.photos.attach(params[:watch][:new_photos]) if params.dig(:watch, :new_photos).present?
    (params.dig(:watch, :remove_photo_ids) || []).each { |id| @watch.photos.find_by(id: id)&.purge_later }
    if @watch.update(watch_params)
      redirect_to @watch, notice: "Watch updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    if @watch.destroy
      redirect_to watches_path, notice: "Watch deleted."
    else
      redirect_to @watch, alert: @watch.errors.full_messages.to_sentence
    end
  end

  private

  def set_watch = @watch = Watch.find(params[:id])

  def watch_params
    params.require(:watch).permit(:code, :brand, :model, :reference_number, :serial_number, :year, :condition,
                                  :box, :papers, :cost_price, :asking_price, :status, :notes)
  end

  def watch_json(w)
    {
      id: w.id, code: w.code, title: w.title, reference_number: w.reference_number, serial_number: w.serial_number,
      asking_price: w.asking_price&.to_s, cost_price: w.cost_price.to_s, status: w.status,
      photo: w.photos.first && url_for(w.photos.first.variant(resize_to_fill: [ 160, 160 ])),
      supplier: w.supplier && { id: w.supplier.id, name: w.supplier.name, phone: w.supplier.phone }
    }
  end
end
