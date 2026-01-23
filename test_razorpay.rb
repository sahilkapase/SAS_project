
require 'razorpay'

# Mock config
Razorpay.setup('key_id', 'key_secret')

begin
  puts "Attempting fetch(nil)..."
  Razorpay::Payment.fetch(nil)
rescue StandardError => e
  puts "Caught StandardError: #{e.class}: #{e.message}"
rescue Exception => e
  puts "Caught Exception: #{e.class}: #{e.message}"
end
