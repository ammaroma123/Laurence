# Add and remove expense categories and their sub-categories.
class ExpenseCategoriesController < ApplicationController
  def index = @categories = ExpenseCategory.top.includes(:subcategories)

  def create
    category = ExpenseCategory.new(params.require(:expense_category).permit(:name, :parent_id))
    if category.save
      redirect_to expense_categories_path, notice: category.parent ? "#{category.name} added under #{category.parent.name}." : "#{category.name} added."
    else
      redirect_to expense_categories_path, alert: "#{category.name.presence || 'Name'} #{category.errors[:name].first || 'could not be added'}."
    end
  end

  def destroy
    category = ExpenseCategory.find(params[:id])
    category.destroy!
    redirect_to expense_categories_path, notice: "#{category.name} removed from the list. Expenses already saved with it keep it."
  end
end
