class PaymentsController < ApplicationController
  def create
    sale = Sale.find(params[:sale_id])
    payment = sale.payments.new(params.require(:payment).permit(:amount, :method, :paid_on))
    if payment.amount.to_d > sale.balance_due
      redirect_to sale, alert: "That is more than the balance due (#{sale.balance_due.to_fs(:delimited)} QAR)."
    elsif payment.save
      redirect_to sale, notice: "Payment recorded."
    else
      redirect_to sale, alert: payment.errors.full_messages.to_sentence
    end
  end
end
