#!/usr/bin/env bash
# Start puma using binstub generated during build
set -e

echo "Starting puma server..."

# Use the binstub created during build
exec bin/puma -C config/puma.rb
