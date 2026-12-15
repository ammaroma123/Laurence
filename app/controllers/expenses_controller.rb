class ExpensesController < ApplicationController
  before_action :set_expense, only: %i[edit update destroy]
  before_action :require_owner!, only: :destroy

  def index
    @from = parse_date(params[:from]) || Date.current.beginning_of_month
    @to = parse_date(params[:to]) || Date.current
    @expenses = Expense.where(spent_on: @from..@to).order(spent_on: :desc, created_at: :desc)
    @expenses = @expenses.where(category: params[:category]) if params[:category].present?
    @by_category = @expenses.reorder(nil).group(:category).sum(:amount).sort_by { |_, v| -v }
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
    redirect_to expenses_path, notice: "Expense deleted."
  end

  private

  def set_expense = @expense = Expense.find(params[:id])
  def expense_params = params.require(:expense).permit(:spent_on, :category, :description, :amount, :paid_by)

  def parse_date(value)
    Date.iso8601(value) if value.present?
  rescue Date::Error
    nil
  end
end
