#!/usr/bin/env bash

export PATH="/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:$PATH"
export LANG="en_US.UTF-8"
export LC_ALL="en_US.UTF-8"

SETTINGS="$HOME/.config/omniwm/settings.toml"
HELPER="$HOME/.config/omniwm/shell/widgets/gap/gap-helper.py"

if [ "$1" = "cycle" ] && [ -f "$HELPER" ]; then
  python3 "$HELPER" cycle >/dev/null 2>&1 || true
fi

MODE="?"
if [ -f "$SETTINGS" ]; then
  LEFT="$(awk -F' = ' '/^left = /{print $2; exit}' "$SETTINGS")"
  case "$LEFT" in
    0|0.0)     MODE="default" ;;
    37.5)      MODE="medium" ;;
    100|100.0) MODE="large" ;;
    150|150.0) MODE="xl" ;;
    "")        MODE="?" ;;
    *)         MODE="${LEFT%.0}px" ;;
  esac
fi

sketchybar --set gap label="$MODE"