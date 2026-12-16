class ExpensesController < ApplicationController
  before_action :set_expense, only: %i[edit update destroy]

  def index
    @from = parse_date(params[:from]) || Date.current.beginning_of_month
    @to = parse_date(params[:to]) || Date.current
    @expenses = Expense.where(spent_on: @from..@to).order(spent_on: :desc, created_at: :desc)
    @tree = ExpenseCategory.tree
    @expenses = @expenses.where(category: params[:category]) if params[:category].present?
    @expenses = @expenses.where(subcategory: params[:subcategory]) if params[:category].present? && params[:subcategory].present?
    sums = @expenses.reorder(nil).group(:category, :subcategory).sum(:amount)
    # [ [category, total, [[sub-category, sum], ...]], ... ] biggest first
    @by_category = sums.group_by { |(cat, _), _| cat }.map { |cat, rows| [ cat, rows.sum { |_, v| v }, rows.map { |(_, sub), v| [ sub, v ] }.sort_by { |_, v| -v } ] }.sort_by { |_, total, _| -total }
  end

  def new = @expense = Expense.new(spent_on: Date.current)

  def create
    @expense = Expense.new(expense_params.merge(user: current_user))
    if @expense.save
      redirect_to expenses_path, notice: "Expense saved."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit; end

  def update
    if @expense.update(expense_params)
      redirect_to expenses_path, notice: "Expense updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @expense.destroy!
    redirect_to expenses_path(params.permit(:from, :to, :category, :subcategory)), notice: "Expense of #{helpers.qar @expense.amount} removed."
  end

  private

  def set_expense = @expense = Expense.find(params[:id])
  def expense_params = params.require(:expense).permit(:spent_on, :category, :subcategory, :description, :amount, :paid_by)

  def parse_date(value)
    Date.iso8601(value) if value.present?
  rescue Date::Error
    nil
  end
end
