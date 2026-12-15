# Extra costs on a piece (owner only: cost is confidential).
class ItemCostsController < ApplicationController
  before_action :require_owner!

  def create
    item = Item.find(params[:item_id])
    cost = item.item_costs.new(params.require(:item_cost).permit(:description, :amount, :spent_on).merge(user: current_user))
    cost.spent_on ||= Date.current
    if cost.save
      redirect_to item_path(item, anchor: "costs"), notice: "#{cost.description} added to the cost."
    else
      redirect_to item_path(item, anchor: "costs"), alert: cost.errors.full_messages.to_sentence
    end
  end

  def destroy
    item = Item.find(params[:item_id])
    item.item_costs.find(params[:id]).destroy!
    redirect_to item_path(item, anchor: "costs"), notice: "Cost removed."
  end
end
