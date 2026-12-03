#!/bin/bash
cd $HOME/work/aoc-2026 || exit 1
PIXI_BIN="$(command -v pixi || echo "$HOME/.pixi/bin/pixi")"
eval "$("$PIXI_BIN" shell-hook)"
exec mojo-lsp-server -I . "$@"
