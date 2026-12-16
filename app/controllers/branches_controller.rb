# Stores: each city of the store, who holds pieces there, and what
# it is all worth (in the city's currency and in QAR).
class BranchesController < ApplicationController
  def index
    @branches = current_store.branches.includes(:holders)
    @worth = worth_by(Item.available.group(:branch_id))
  end

  # A new city, added straight from the Stores page.
  def create
    return redirect_to(stock_where_path, alert: "Only the owner can add a city.") unless current_user.owner?
    branch = current_store.branches.new(branch_params)
    branch.rate_to_qar = 1 if branch.rate_to_qar.blank? || branch.currency == "QAR"
    if branch.save
      redirect_to stock_where_path, notice: "#{branch.name} added. Open it to add who holds stock there."
    else
      redirect_to stock_where_path, alert: branch.errors.full_messages.to_sentence
    end
  end

  def show
    @branch = current_store.branches.find(params[:id])
    @holders = @branch.holders.includes(:parent).order(:name)
    @worth_by_holder = worth_by(Item.available.where(branch: @branch).where.not(holder_id: nil).group(:holder_id))
    @unassigned = Item.available.where(branch: @branch, holder_id: nil).with_attached_photos.order(:code)
  end

  private

  # { key => [pieces, value, cost] }. The owner sees value at cost, staff at selling price.
  def worth_by(scope)
    column = scope.group_values.first
    counts = scope.count
    value = Item.worth_by(scope.unscope(:group), column, at_cost: current_user.owner?)
    cost = scope.sum(:cost_price)
    counts.keys.index_with { |k| [ counts[k], value[k].to_d, cost[k].to_d ] }
  end

  def branch_params = params.require(:branch).permit(:name, :currency, :rate_to_qar)
end
