#!/usr/bin/env bash
# exit on error
set -o errexit

# Install dependencies
bundle install

# Precompile assets
bundle exec rake assets:precompile

# Clean old assets
bundle exec rake assets:clean

# Run database migrations
bundle exec rake db:migrate

# Create additional databases if they don't exist
bundle exec rake db:create RAILS_ENV=production || true
bundle exec rake solid_queue:install:migrations
bundle exec rake solid_cache:install:migrations
bundle exec rake solid_cable:install:migrations
bundle exec rake db:migrate RAILS_ENV=production
