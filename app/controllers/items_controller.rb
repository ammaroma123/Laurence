class ItemsController < ApplicationController
  include PicksWhereabouts
  before_action :set_item, only: %i[show edit update destroy move send_out bring_back]

  def index
    @status = params[:status].presence_in(Item::STATUSES)
    @category = params[:category].presence_in(Shop::CATEGORIES.keys)
    @show_all = params[:view] == "all"
    @every_store = params[:stores] == "all" && current_user.full_access?
    base = @every_store ? Item.all_stores : Item.all
    @items = base.search(params[:q]).includes(:supplier, :sale_items, :branch, :item_costs, store: :branches, holder: { parent: :parent }).with_attached_photos.by_priority
    @items = @items.available unless @show_all || @status
    @items = @items.where(status: @status) if @status
    @items = @items.where(category: @category) if @category
    @items = @items.where(series: params[:series]) if params[:series].present?
    @available_count = base.available.count
    @all_count = base.count
    @items = @items.limit(300)
  end

  # JSON search used by the Sell screen. Only items that can still be sold.
  def lookup
    items = Item.search(params[:q]).available.includes(:supplier, :branch, holder: :parent).with_attached_photos.by_priority.limit(12).to_a
    # The owner also sees matches in their other shops, marked with the shop name.
    if current_user.full_access? && params[:q].present?
      items += Item.all_stores.where.not(store_id: current_store.id).search(params[:q]).available
                   .includes(:store, :branch, holder: :parent).with_attached_photos.by_priority.limit(8)
    end
    render json: items.map { |i| item_json(i) }
  end

  def show
    @movements = @item.movements.includes(:taken_by, :checked_by, :sale).recent
  end

  def new
    redirect_to new_purchase_path
  end

  def edit; end

  def update
    @item.photos.attach(params[:item][:new_photos]) if params.dig(:item, :new_photos).present?
    (params.dig(:item, :remove_photo_ids) || []).each { |id| @item.photos.find_by(id: id)&.purge_later }
    @item.assign_attributes(item_params)
    @item.assign_attributes(picked_whereabouts(params.dig(:item, :whereabouts))) if current_user.full_access? && params.dig(:item, :whereabouts)
    moved = @item.branch_id_changed? || @item.holder_id_changed?
    saved = Item.transaction do
      @item.save && (!moved || @item.movements.create!(reason: "M", taken_by: current_user, taken_on: Date.current, closed_on: Date.current,
                                                        checked_by: current_user, details: "Now in #{@item.whereabouts}"))
    end
    if saved
      redirect_to @item, notice: moved ? "Updated. It's now in #{@item.whereabouts}." : "Item updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    if @item.destroy
      redirect_to items_path, notice: "Item deleted."
    else
      redirect_to @item, alert: "This item has history (sales or movements), so it can't be deleted."
    end
  end

  # M = moved to another spot in the shop.
  def move
    to = params[:location].to_s.strip.upcase
    return redirect_to(@item, alert: "#{to.presence || 'That'} is not on the shop map.") unless Shop.location_ok?(current_store, to)
    @item.move_to!(to, user: current_user)
    redirect_to @item, notice: "Moved to #{to}. Update the tray cards for #{@item.location_previously_was || 'the old spot'} and #{to}."
  end

  # R = out for repair / sizing, RS = return to supplier.
  def send_out
    reason = params[:reason].presence_in(%w[R RS])
    return redirect_to(@item, alert: "Pick a reason.") unless reason
    return redirect_to(@item, alert: "This item is not in the shop.") unless @item.in_stock? || @item.reserved?
    Item.transaction do
      @item.movements.create!(reason: reason, from_location: @item.location, details: params[:details],
                              taken_by: current_user, taken_on: Date.current,
                              closed_on: (Date.current if reason == "RS"), checked_by: (current_user if reason == "RS"))
      @item.update!(status: reason == "R" ? "out_for_repair" : "returned_to_supplier", location: nil)
    end
    redirect_to @item, notice: reason == "R" ? "Logged as out for repair. The line stays open until it's back." : "Logged as returned to supplier."
  end

  # Closes an open repair line and puts the item back on the map.
  def bring_back
    to = params[:location].to_s.strip.upcase
    return redirect_to(@item, alert: "#{to.presence || 'That'} is not on the shop map.") unless Shop.location_ok?(current_store, to)
    line = @item.movements.open.where(reason: "R").last
    return redirect_to(@item, alert: "No open repair line for this item.") unless line
    Item.transaction do
      line.close!(user: current_user, back_to: to)
      @item.update!(status: "in_stock", location: to)
    end
    redirect_to @item, notice: "Back in stock at #{to}."
  end

  private

  # The owner can open a piece from another store (from the every-store search);
  # the app switches to that store so everything on the page matches.
  def set_item
    @item = Item.find_by(id: params[:id])
    return if @item
    other = Item.all_stores.find(params[:id])
    raise ActiveRecord::RecordNotFound unless current_user.full_access?
    session[:store_id] = Current.store = other.store
    flash.now[:notice] = "Switched to #{other.store.name}."
    @item = other
  end

  # Location and status (other than reserving) change only through the
  # movement log; cost is owner-only.
  def item_params
    permitted = params.require(:item).permit(:brand, :model, :reference_number, :serial_number, :year, :condition,
                                             :box, :papers, :jewelry_type, :karat, :weight_grams, :stones, :diamond_carat, :diamond_clarity, :diamond_color, :receipt_number,
                                             :cost_price, :asking_price, :status, :notes)
    permitted.delete(:cost_price) unless current_user.full_access?
    permitted.delete(:status) unless Item::AVAILABLE.include?(@item.status) && Item::AVAILABLE.include?(permitted[:status])
    permitted
  end

  def item_json(i)
    {
      id: i.id, code: i.code, title: i.title, reference_number: i.reference_number, serial_number: i.serial_number,
      location: i.location, whereabouts: i.whereabouts, store: i.store.name, asking_price: i.asking_price&.to_s, currency: i.branch.currency, price_label: i.asking_price && helpers.money(i.asking_price, i.branch.currency), other_store: i.store_id != current_store.id, supplier: i.supplier&.name, outside: i.outside_home?, sold_before: i.sold_before?, status: i.status,
      photo: i.photos.first && url_for(i.photos.first.variant(resize_to_fill: [ 160, 160 ]))
    }
  end
end
