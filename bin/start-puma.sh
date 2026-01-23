#!/usr/bin/env bash
# Wrapper script to ensure puma can be found
# This script works regardless of how bundler is configured

set -e

# First try to use the binstub if it exists
if [ -f "bin/puma" ]; then
  echo "Using puma binstub..."
  exec bin/puma -C config/puma.rb
fi

# If binstub doesn't exist, install it
echo "Generating puma binstub..."
bundle binstubs puma --force

# Now use the binstub
exec bin/puma -C config/puma.rb
