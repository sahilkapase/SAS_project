Rails.configuration.razorpay = {
  key_id: ENV['RAZORPAY_KEY_ID'],
  key_secret: ENV['RAZORPAY_KEY_SECRET']
}

Razorpay.setup(Rails.configuration.razorpay[:key_id], Rails.configuration.razorpay[:key_secret])
