class CodeSeriesController < ApplicationController
  before_action :require_owner!

  def create
    store = Store.find(params[:store_id])
    series = store.code_series.new(params.require(:code_series).permit(:code, :name, :category, :ownership, :supplier_id))
    series.position = store.code_series.maximum(:position).to_i + 1
    if series.save
      redirect_to edit_store_path(store), notice: "#{series.code} added."
    else
      redirect_to edit_store_path(store), alert: series.errors.full_messages.to_sentence
    end
  end
end
