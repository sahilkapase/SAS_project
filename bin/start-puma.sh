#!/usr/bin/env bash
# Wrapper script to start puma with proper bundler configuration
set -e

echo "Starting puma server..."

# Ensure bundler can find the gems installed during build
export BUNDLE_GEMFILE=/opt/render/project/src/Gemfile

# Use bundle exec with the installed gems
exec bundle exec puma -C config/puma.rb
