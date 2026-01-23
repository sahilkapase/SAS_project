class UsersController < ApplicationController
  before_action :authenticate_user!
  
  def upgrade_plan
    razorpay_payment_id = params[:razorpay_payment_id]
    
    if razorpay_payment_id.present?
      # In production, verify payment with Razorpay API
      # For now, we'll trust the payment ID
      
      if current_user.upgrade_to_amaze!
        render json: { success: true, message: 'Successfully upgraded to Amaze plan!' }
      else
        render json: { success: false, message: 'Failed to upgrade plan' }, status: :unprocessable_entity
      end
    else
      render json: { success: false, message: 'Payment ID required' }, status: :bad_request
    end
  end
end
