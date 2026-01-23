#!/usr/bin/env bash
# Start puma using binstub generated during build
set -e

echo "Starting puma server..."

# Use bundle exec for reliable execution in production
exec bundle exec puma -C config/puma.rb
