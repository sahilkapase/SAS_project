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

# solid_queue, solid_cache, solid_cable install tasks removed as they are one-time setup tasks.
# Migrations should be checked into the repository.

# Ensure all bin scripts are executable
chmod +x bin/*

# Run any new migrations
bundle exec rake db:migrate
