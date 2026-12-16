class ReportsController < ApplicationController
  # Sales report for a date range. Cost and profit are owner only (cost is confidential).
  def sales
    @from = parse_date(params[:from]) || Date.current.beginning_of_month
    @to = parse_date(params[:to]) || Date.current
    @sales = Sale.where(sold_on: @from..@to).where.not(status: "cancelled")
                 .includes(:customer, :payments, :sale_returns, sale_items: { item: :item_costs }, sale_returns: :return_items).order(:sold_on, :id)
    @rows = @sales.map { |s| row_for(s) }
    @expenses = Expense.where(spent_on: @from..@to).sum(:amount)
    @totals = %i[subtotal discount total paid bank_fee balance refunded cost profit].index_with { |k| @rows.sum { |r| r[k] } }
    @by_method = Payment.joins(:sale).where(sales: { id: @sales.map(&:id) }).group(:method).sum(:amount)

    respond_to do |format|
      format.html
      format.xlsx do
        send_data xlsx, filename: "sales-#{@from}-to-#{@to}.xlsx",
                        type: "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"
      end
    end
  end

  private

  def row_for(sale)
    returned = sale.sale_returns.flat_map(&:return_items).map(&:item_id)
    kept = sale.sale_items.reject { |si| returned.include?(si.item_id) }
    cost = kept.sum { |si| si.item.total_cost }
    refunded = sale.sale_returns.sum(&:refund_amount)
    paid = sale.payments.sum(&:amount)
    { sale: sale, date: sale.sold_on, number: sale.number, customer: sale.customer.name,
      items: sale.sale_items.map { |si| si.item.code }.join(", "),
      subtotal: sale.sale_items.sum(&:price), discount: sale.discount, total: sale.total, paid: paid, bank_fee: sale.payments.sum(&:bank_fee),
      balance: sale.total - paid, refunded: refunded, cost: cost, profit: sale.total - refunded - cost }
  end

  def xlsx
    owner = current_user.may?(:costs)
    package = Axlsx::Package.new
    package.workbook.add_worksheet(name: "Sales") do |sheet|
      bold = sheet.styles.add_style(b: true)
      money = sheet.styles.add_style(num_fmt: 4)
      headers = [ "Date", "Invoice", "Customer", "Items", "Subtotal", "Discount", "Total", "Paid", "Bank charge", "Balance", "Refunded" ]
      headers += [ "Cost", "Profit" ] if owner
      sheet.add_row [ "Sales #{@from} to #{@to}" ], style: bold
      sheet.add_row headers, style: bold
      @rows.each do |r|
        values = [ r[:date], r[:number], r[:customer], r[:items], r[:subtotal], r[:discount], r[:total], r[:paid], r[:bank_fee], r[:balance], r[:refunded] ]
        values += [ r[:cost], r[:profit] ] if owner
        sheet.add_row values.map { |v| v.is_a?(BigDecimal) ? v.to_f : v }, style: [ nil, nil, nil, nil ] + [ money ] * (values.size - 4)
      end
      totals = [ "Total", nil, nil, nil ] + %i[subtotal discount total paid bank_fee balance refunded].map { |k| @totals[k].to_f }
      totals += [ @totals[:cost].to_f, @totals[:profit].to_f ] if owner
      sheet.add_row totals, style: bold
      sheet.add_row []
      sheet.add_row [ "Expenses", @expenses.to_f ], style: bold
      sheet.add_row [ "Profit after expenses", (@totals[:profit] - @expenses).to_f ], style: bold if owner
    end
    package.to_stream.read
  end

  def parse_date(value)
    Date.iso8601(value) if value.present?
  rescue Date::Error
    nil
  end
end
