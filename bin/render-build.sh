#!/usr/bin/env bash
# exit on error
set -o errexit

# Install dependencies and generate binstubs
bundle config set --local without 'development test'
bundle install --jobs 4 --retry 3

# Generate binstubs for puma to ensure executable is available
bundle binstubs puma --force

# Precompile assets
bundle exec rake assets:precompile

# Clean old assets
bundle exec rake assets:clean

# Run database migrations
bundle exec rake db:migrate

# Install SolidQueue, SolidCache, and SolidCable
bundle exec rake solid_queue:install || true
bundle exec rake solid_cache:install || true
bundle exec rake solid_cable:install || true

# Run any new migrations
bundle exec rake db:migrate
