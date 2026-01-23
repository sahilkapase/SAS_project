    class RegistrationsController < Devise::RegistrationsController

    before_action :configure_permitted_parameters, only: [:create, :update]

def create
    build_resource(sign_up_params)
    
    if params[:user][:organization_name].present?
      resource.organization = Organization.create(name: params[:user][:organization_name])
      resource.admin = true
    end

    begin
      resource.class.transaction do
          
          resource.save
          
          yield resource if block_given?
          
          if resource.persisted?
              
              if resource.plan == 'free'
                  
                  # No payment required for free plan
                  save_user_and_redirect(resource)
                  
              else
                  
                  # Payment logic for Amaze plan
                  process_payment_and_registration(resource)
                  
              end
              
          else
              
              clean_up_passwords resource
              
              set_minimum_password_length
              
              respond_with resource
              
          end
          
      end
    rescue Net::SMTPAuthenticationError, Net::SMTPServerBusy, Net::SMTPFatalError, Net::SMTPUnknownError, Errno::ECONNREFUSED, Net::OpenTimeout, Net::ReadTimeout, Timeout::Error => e
      flash[:error] = "Payment processed but account creation failed due to email system error: #{e.message}. Please contact support."
      resource.destroy if resource.persisted?
      clean_up_passwords resource
      set_minimum_password_length
      return if performed?
      render :new
    end
end

def update
  self.resource = resource_class.to_adapter.get!(send(:"current_#{resource_name}").to_key)
  prev_unconfirmed_email = resource.unconfirmed_email if resource.respond_to?(:unconfirmed_email)

  # Handle organization creation if organization_name is provided
  if params[:organization_name].present? && resource.organization.nil?
    organization = Organization.create(name: params[:organization_name])
    if organization.persisted?
      resource.organization = organization
      resource.admin = true
      resource.save
      redirect_to edit_user_registration_path, notice: "Organization '#{organization.name}' created successfully! You are now the admin."
      return
    else
      flash[:alert] = "Failed to create organization: #{organization.errors.full_messages.join(', ')}"
      render :edit and return
    end
  end

  resource_updated = update_resource(resource, account_update_params)
  yield resource if block_given?
  
  if resource_updated
    bypass_sign_in resource, scope: resource_name if sign_in_after_change_password?
    
    respond_to do |format|
      format.html do
        set_flash_message_for_update(resource, prev_unconfirmed_email)
        redirect_to after_update_path_for(resource)
      end
      format.json { render json: { success: true, message: "Profile updated successfully" } }
    end
  else
    clean_up_passwords resource
    set_minimum_password_length
    respond_with resource
  end
end

private

def save_user_and_redirect(resource)
    if resource.active_for_authentication?
        set_flash_message :notice, :signed_up if is_flashing_format?
        sign_up(resource_name, resource)
        respond_with resource, location: after_sign_up_path_for(resource)
    else
        set_flash_message :notice, :"signed_up_but_#{resource.inactive_message}" if is_flashing_format?
        expire_data_after_sign_in!
        respond_with resource, location: after_inactive_sign_up_path_for(resource)
    end
end

def process_payment_and_registration(resource)
    begin
      @payment = Payment.new({ 
          email: params["user"]["email"],
          razorpay_payment_id: params[:payment] ? params[:payment]["razorpay_payment_id"] : nil, 
          user_id: resource.id 
      })
      
      flash[:error] = "Please check registration errors" unless @payment.valid?
        
      result = @payment.process_payment
      if result[:success]
        @payment.save
      else
        raise Exception.new(result[:error])
      end
    rescue Exception => e
        flash[:error] = e.message
        resource.destroy
        puts 'Payment failed'
        render :new and return
    end
    
    # After successful payment and registration
    if resource.active_for_authentication?
        
        set_flash_message :notice, :signed_up if is_flashing_format?
        
        sign_up(resource_name, resource)
        
        respond_with resource, location: after_sign_up_path_for(resource)
        
    else
        # User needs to confirm email - redirect to confirmation instructions
        set_flash_message :notice, :"signed_up_but_#{resource.inactive_message}" if is_flashing_format?
        
        expire_data_after_sign_in!
        
        # Generate the confirmation URL and redirect the user there directly
        confirmation_url = user_confirmation_url(confirmation_token: resource.confirmation_token)
        
        flash[:notice] = "Payment successful! Please confirm your email to activate your account. Redirecting to confirmation..."
        
        redirect_to confirmation_url and return
        
    end
end

protected

def configure_permitted_parameters
  devise_parameter_sanitizer.permit(:sign_up, keys: [:payment, :plan, :organization_name])
  devise_parameter_sanitizer.permit(:account_update, keys: [:avatar, :bio])
end

def update_resource(resource, params)
  # Allow updating without password if password is blank
  if params[:password].blank? && params[:password_confirmation].blank?
    params.delete(:password)
    params.delete(:password_confirmation)
    params.delete(:current_password)
    resource.update_without_password(params)
  else
    resource.update_with_password(params)
  end
end

end