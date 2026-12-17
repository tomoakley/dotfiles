#!/usr/bin/env bash

set -e

open -a alacritty

url=${1-}
pattern='^https?://[^/?#]+(/[^/?#]+)*/browse/([A-Z][A-Z0-9_]*-[0-9]+)([/?#].*)?$'

if [[ ! $url =~ $pattern ]]; then
  printf 'Usage: %s <Jira issue URL>\n' "${0##*/}" >&2
  exit 2
fi

issue=${BASH_REMATCH[2]}
exec /opt/homebrew/bin/tmux display-popup -E -h 30 -w 100 -T "$issue" \
  "LATUI_RESTORE='issue=$issue' latui-local"
