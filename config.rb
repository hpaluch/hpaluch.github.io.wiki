# switch back to Gollum 4 behaviour,
# where " " in Page name is converted to "-"
# see https://github.com/gollum/gollum/wiki/5.0-release-notes#compatibility-option
# NOTE: You need to pass "--config config.rb" parameter
#       to Gollum - it is ignored otherwise.
Precious::App.wiki_options[:hyphened_tag_lookup] = true

