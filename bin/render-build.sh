#!/usr/bin/env bash
# Build script used by Render (see render.yaml).
set -o errexit
bundle install
npm install
bin/rails assets:precompile
bin/rails assets:clean
bin/rails db:prepare
bin/rails db:seed
