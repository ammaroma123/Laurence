class HoldersController < ApplicationController
  before_action :require_owner!, except: :show
  before_action :set_holder, only: %i[show edit update]

  def show
    @items = @holder.all_items.available.includes(:holder).with_attached_photos.order(:code)
    @direct = @items.select { |i| i.holder_id == @holder.id }
  end

  def create
    branch = current_store.branches.find(params[:branch_id])
    holder = branch.holders.new(holder_params)
    if holder.save
      redirect_to branch_path(branch), notice: "#{holder.name} added."
    else
      redirect_to branch_path(branch), alert: holder.errors.full_messages.to_sentence
    end
  end

  def edit; end

  def update
    if @holder.update(holder_params)
      redirect_to @holder, notice: "Saved."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def set_holder
    @holder = Holder.joins(:branch).where(branches: { store_id: current_store.id }).find(params[:id])
  end

  def holder_params = params.require(:holder).permit(:name, :phone, :notes, :parent_id)
end
