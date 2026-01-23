#!/usr/bin/env bash
# exit on error
set -o errexit

# Install dependencies with deployment flag
bundle config set --local deployment 'true'
bundle config set --local without 'development test'
bundle install

# Precompile assets
bundle exec rake assets:precompile

# Clean old assets
bundle exec rake assets:clean

# Run database migrations
bundle exec rake db:migrate

# Install SolidQueue, SolidCache, and SolidCable migrations
bundle exec rake solid_queue:install:migrations || true
bundle exec rake solid_cache:install:migrations || true
bundle exec rake solid_cable:install:migrations || true

# Run any new migrations
bundle exec rake db:migrate
