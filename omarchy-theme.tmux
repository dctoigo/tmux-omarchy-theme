#!/usr/bin/env bash
# Ponto de entrada do plugin (TPM ou run-shell).
dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
tmux set -g @omarchy_theme_dir "$dir"
"$dir/scripts/border-color.sh"
tmux source-file "$dir/theme.conf"
