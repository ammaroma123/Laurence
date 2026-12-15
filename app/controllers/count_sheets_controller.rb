class CountSheetsController < ApplicationController
  before_action { redirect_to(root_path, alert: "This store doesn't use the shelf map.") unless current_store.uses_shelf_map }
  before_action :set_sheet, only: %i[show update close owner_check]
  before_action :require_owner!, only: :owner_check

  def index
    @sheets = CountSheet.order(counted_on: :desc).limit(60)
    @today = CountSheet.find_by(counted_on: Date.current)
  end

  def create
    redirect_to CountSheet.start!(Date.current)
  end

  def show
    @sheet.refresh_expected!
    @counts = @sheet.location_counts.includes(:morning_by, :evening_by)
  end

  def update
    return redirect_to(@sheet, alert: "This sheet is closed.") if @sheet.closed?
    LocationCount.transaction do
      (params[:counts] || {}).each do |id, attrs|
        lc = @sheet.location_counts.find(id)
        morning = attrs[:morning_count].presence&.to_i
        evening = attrs[:evening_count].presence&.to_i
        lc.morning_by = current_user if morning != lc.morning_count
        lc.evening_by = current_user if evening != lc.evening_count
        lc.update!(morning_count: morning, evening_count: evening, note: attrs[:note].presence)
      end
    end
    redirect_to count_sheet_path(@sheet, anchor: params[:anchor]), notice: "Counts saved."
  end

  def close
    if @sheet.close!(current_user)
      redirect_to @sheet, notice: "Day closed. All counts are accounted for."
    else
      redirect_to @sheet, alert: "Can't close yet. #{@sheet.problems.first(3).join('; ')}#{' …' if @sheet.problems.size > 3}"
    end
  end

  def owner_check
    @sheet.update!(owner_checked_at: Time.current, owner_checked_by: current_user)
    redirect_to @sheet, notice: "Owner check recorded."
  end

  private

  def set_sheet = @sheet = CountSheet.find(params[:id])
end
