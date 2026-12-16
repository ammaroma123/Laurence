class PaymentsController < ApplicationController
  def create
    sale = Sale.find(params[:sale_id])
    payment = sale.payments.new(params.require(:payment).permit(:amount, :method, :paid_on))
    if payment.amount.to_d > sale.balance_due
      redirect_to sale, alert: "That is more than the balance due (#{sale.balance_due.to_fs(:delimited)} QAR)."
    elsif payment.save
      redirect_to sale, notice: payment.waiting_for_bank? ? "Card payment recorded. The sale stays open until the bank sends the money." : "Payment recorded."
    else
      redirect_to sale, alert: payment.errors.full_messages.to_sentence
    end
  end

  # The card money reached the bank: record what arrived; the rest is the bank's cut.
  def confirm
    sale = Sale.find(params[:sale_id])
    payment = sale.payments.waiting_for_bank.find(params[:id])
    received = params[:received].to_s.delete(",")
    on = Date.iso8601(params[:received_on].presence || Date.current.iso8601)
    payment.confirm_bank!(received: received, on: on, user: current_user)
    fee = payment.bank_fee
    redirect_to sale, notice: fee.positive? ? "Bank money recorded. The bank kept #{helpers.qar fee}, saved under Expenses as #{Payment::FEE_SUBCATEGORY}." : "Bank money recorded in full."
  rescue ArgumentError, Date::Error => e
    redirect_to sale, alert: e.message
  end
end
