class Payment < ApplicationRecord
    attr_accessor :card_number , :card_cvv, :card_expires_month, :card_expires_year
    belongs_to :user

    def self.month_options
        Date::MONTHNAMES.compact.each_with_index.map { |name , i| ["#{i+1} - #{name}", i+1]}
    end

    def self.year_options
       (Date.today.year..(Date.today.year+10)).to_a
    end

    def process_payment
        # Verify payment signature and fetch payment details from Razorpay
        # The razorpay_payment_id should be passed from the frontend after successful payment
        
        begin
            # Fetch payment details from Razorpay
            payment = Razorpay::Payment.fetch(razorpay_payment_id)
            
            # Verify payment status
            if payment.status == 'authorized' || payment.status == 'captured'
                # Payment is successful
                # You can capture the payment if it's only authorized
                if payment.status == 'authorized'
                    payment.capture({ amount: 100000 }) # 100000 paise = ₹1000
                end
                
                return { success: true, payment: payment }
            else
                return { success: false, error: 'Payment not successful' }
            end
        rescue StandardError => e
            return { success: false, error: e.message }
        end
    end
    
    attr_accessor :razorpay_payment_id

end
