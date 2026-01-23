require "test_helper"

class RegistrationsControllerTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  test "should sign up user with free plan without payment" do
    assert_difference("User.count") do
      post user_registration_path, params: {
        user: {
          email: "free_user@example.com",
          password: "password123",
          password_confirmation: "password123",
          plan: "free"
        }
      }
    end

    user = User.last
    assert_equal "free", user.plan
    assert_nil Payment.find_by(user: user)
    assert_redirected_to root_path # or wherever after_sign_up_path_for redirects
  end

  test "should require payment for amaze plan" do
    # This should fail because we are not providing payment details
    assert_no_difference("User.count") do
      post user_registration_path, params: {
        user: {
          email: "amaze_user@example.com",
          password: "password123",
          password_confirmation: "password123",
          plan: "amaze"
        },
        payment: {
            razorpay_payment_id: "dummy_id" 
        }
      }
    end
    
    # It might create a payment but fail verification if we mock it, 
    # but here we expect it to fail or at least try to process payment.
    # In my logic:
    # @payment.process_payment will be called.
    # It tries Razorpay::Payment.fetch(razorpay_payment_id)
    # This will raise an error if not mocked.
  end
end
