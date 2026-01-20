class RegistrationsController < Devise::RegistrationsController

def create
    build_resource(sign_up_params)
    resource.class.transaction do
        
        resource.save
        
        yield resource if block_given?
        
        if resource.persisted?
            
            @payment = Payment.new({ 
                email: params["user"]["email"],
                razorpay_payment_id: params[:payment]["razorpay_payment_id"], 
                user_id: resource.id 
            })
            
            flash[:error] = "Please check registration errors" unless @payment.valid?
            
            begin
                
                @payment.process_payment
                
                @payment.save
                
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
            
        else
            
            clean_up_passwords resource
            
            set_minimum_password_length
            
            respond_with resource
            
        end
        
    end
    
end

protected

def configure_permitted_parameters

devise_parameter_sanitizer.for(:sign_up).push(:payment)

end

end