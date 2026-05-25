#!/usr/bin/env bash
set -o errexit

bundle install
bundle exec rails assets:precompile 2>/dev/null || true
bundle exec rails db:prepare
bundle exec rails db:seed
