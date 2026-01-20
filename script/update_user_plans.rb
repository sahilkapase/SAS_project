#!/usr/bin/env ruby
# Script to update existing users with default plan

# Load Rails environment
require_relative '../config/environment'

puts "Updating existing users with default plan..."

# Update all users without a plan
users_updated = 0
User.where(plan: nil).find_each do |user|
  user.update(plan: 'Premium')
  users_updated += 1
  puts "Updated user: #{user.email} with Premium plan"
end

puts "\nTotal users updated: #{users_updated}"
puts "Done!"
