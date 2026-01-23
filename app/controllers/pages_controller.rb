class PagesController < ApplicationController
  def pricing
    @plans = {
      free: {
        name: 'Free Plan',
        price: 0,
        features: ['1 Project', 'Basic Support', 'Basic Features', 'Community Access']
      },
      amaze: {
        name: 'Amaze Plan',
        price: 1000,
        features: ['Unlimited Projects', 'Priority Support', 'All Features', 'Project Templates', 'Advanced Analytics', 'Export/Import', 'Custom Branding']
      }
    }
  end
end
