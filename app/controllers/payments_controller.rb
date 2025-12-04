class PaymentsController < ApplicationController
  skip_before_action :verify_authenticity_token, only: [:client_token]

  def new
  end

  def client_token
    render json: { clientToken: generate_client_token }
  end

  def create
    result = Braintree::Transaction.sale(
      amount: params[:amount],
      payment_method_nonce: params[:payment_method_nonce],
      options: {
        submit_for_settlement: true
      }
    )

    if result.success?
      render json: { 
        success: true, 
        transaction_id: result.transaction.id,
        amount: result.transaction.amount
      }
    else
      render json: { 
        success: false, 
        message: result.message 
      }, status: :unprocessable_entity
    end
  end

  private

  def generate_client_token
    Braintree::ClientToken.generate
  end
end

