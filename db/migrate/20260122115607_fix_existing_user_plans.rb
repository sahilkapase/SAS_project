class FixExistingUserPlans < ActiveRecord::Migration[8.1]
  def up
    # Update existing users with 'Premium' plan to 'amaze'
    User.where(plan: 'Premium').update_all(plan: 'amaze')
    
    # Update any users with null or empty plan to 'free'
    User.where(plan: [nil, '']).update_all(plan: 'free')
    
    # Update any users with invalid plans to 'free'
    User.where.not(plan: ['free', 'amaze']).update_all(plan: 'free')
  end

  def down
    # Revert amaze plans back to Premium
    User.where(plan: 'amaze').update_all(plan: 'Premium')
  end
end
