# Tray Card (manual form 1), printable from the system so the paper always matches.
class TrayCardsController < ApplicationController
  before_action { redirect_to(root_path, alert: "This store doesn't use the shelf map.") unless current_store.uses_shelf_map }
  def index
    counts = Item.available.where.not(location: nil).group(:location).count
    @locations = (Shop::LOCATIONS + counts.keys).uniq.map { |l| [ l, counts[l].to_i ] }
  end

  def show
    @location = params[:location].to_s.upcase
    return redirect_to(tray_cards_path, alert: "#{@location} is not on the shop map.") unless Shop.valid_location?(@location)
    @items = Item.available.where(location: @location).order(:code)
    arrivals = Movement.where(back_to_location: @location).group(:item_id).maximum(:taken_on)
    @date_in = @items.to_h { |i| [ i.id, arrivals[i.id] || i.created_at.to_date ] }
    # Pieces that left this spot in the last 30 days, so the card shows date out too.
    @left = Movement.where(from_location: @location, taken_on: 30.days.ago.to_date..).where.not(item_id: @items.select(:id))
                    .includes(:item).order(:taken_on)
  end
end
