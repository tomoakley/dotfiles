#!/usr/bin/env bash

set -e

open -a alacritty

URL=$1

REPO=$(echo "$URL" | awk -F/ '{print $5}')
PR_NUMBER=$(echo "$URL" | awk -F/ '{print $7}')
PATH_TO_REPO=~/code/$REPO

/opt/homebrew/bin/tmux display-popup -d "$PATH_TO_REPO" -E -h 80% -w 80% -T "$PR_NUMBER" "/opt/homebrew/bin/nvim -c 'nnoremap <C-c> :qa!<CR>' -c 'nnoremap <leader>r :Octo review start<CR>' -c 'nnoremap <leader>Z :silent !~/.local/bin/gh-to-octo-full.sh $URL &<CR>:qa!<CR>' -c ':silent Octo pr edit $PR_NUMBER'"
