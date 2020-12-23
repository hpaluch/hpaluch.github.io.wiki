#!/bin/sh

set -xe
# Gollum stopped replacing spaces ' ' with dashes '-'
# https://github.com/gollum/gollum/wiki/5.0-release-notes#use-spaces-in-filenames
# using --lenient-tag-lookup to force old behaviour
bundler exec gollum --lenient-tag-lookup "$@"

