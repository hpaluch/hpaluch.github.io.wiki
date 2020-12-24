#!/bin/sh

set -xe
# Gollum stopped replacing spaces ' ' with dashes '-'
# custom config.rb restores back this behaviour
# see: https://github.com/gollum/gollum/wiki/5.0-release-notes#compatibility-option
bundler exec gollum --config $(dirname $0)/config.rb "$@"

