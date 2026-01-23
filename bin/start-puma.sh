#!/usr/bin/env bash
# Wrapper script to start puma with gems accessible in runtime environment
set -e

echo "Starting puma server..."
echo "Ensuring gems are accessible in runtime environment..."

# Install gems in the runtime environment (uses cached gems from build)
bundle install --jobs 4 --retry 3

# Generate puma binstub now that gems are accessible
bundle binstubs puma --force

# Use the binstub to start puma
exec bin/puma -C config/puma.rb
