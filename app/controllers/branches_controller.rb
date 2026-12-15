# Where the stock is: each city of the store, who holds pieces there, and what
# it is all worth (in the city's currency and in QAR).
class BranchesController < ApplicationController
  def index
    @branches = current_store.branches.includes(:holders)
    @worth = worth_by(Item.available.group(:branch_id))
  end

  def show
    @branch = current_store.branches.find(params[:id])
    @holders = @branch.holders.includes(:parent).order(:name)
    @worth_by_holder = worth_by(Item.available.where(branch: @branch).where.not(holder_id: nil).group(:holder_id))
    @unassigned = Item.available.where(branch: @branch, holder_id: nil).with_attached_photos.order(:code)
  end

  private

  # { key => [pieces, selling value, cost] }
  def worth_by(scope)
    counts = scope.count
    asking = scope.sum(:asking_price)
    cost = scope.sum(:cost_price)
    counts.keys.index_with { |k| [ counts[k], asking[k].to_d, cost[k].to_d ] }
  end
end
