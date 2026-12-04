#!/usr/bin/env bash

# Dynamic Light / Dark palette synced to macOS appearance
# Accents matched to OmniWM neon mint (#00FCA1) & border green (#40FF00)

if [ "$(defaults read -g AppleInterfaceStyle 2>/dev/null)" = "Dark" ]; then
  export SYSTEM_THEME="dark"

  export BAR_COLOR=0xd9101418
  export BAR_BORDER_COLOR=0x4000fca1

  export SPACE_BG_COLOR=0xb31b222c
  export SPACE_BORDER_COLOR=0x30ffffff
  export ITEM_BG_COLOR=0x99182026
  export ITEM_BORDER_COLOR=0x33ffffff
  export POPUP_BG_COLOR=0xf0161b22
  export SLIDER_TRACK_COLOR=0x40ffffff

  export ACCENT_COLOR=0xff00fca1
  export ACCENT_GREEN=0xff40ff00
  export ACCENT_BG_COLOR=0x2e00fca1

  export TEXT_COLOR=0xfff0f6fc
  export MUTED_COLOR=0xff9ea7b3
  export APPLE_LOGO_COLOR=0xffffffff
  export DIM_COLOR=0xff484f58
  export ACTIVE_TEXT_COLOR=0xff0d1117
else
  export SYSTEM_THEME="light"

  export BAR_COLOR=0xd9f4f6f8
  export BAR_BORDER_COLOR=0x5500a86b

  export SPACE_BG_COLOR=0xcce4e9ef
  export SPACE_BORDER_COLOR=0x2e000000
  export ITEM_BG_COLOR=0xb3e5e9ee
  export ITEM_BORDER_COLOR=0x26000000
  export POPUP_BG_COLOR=0xf4f4f6f8
  export SLIDER_TRACK_COLOR=0x26000000

  export ACCENT_COLOR=0xff008f5a
  export ACCENT_GREEN=0xff00b85c
  export ACCENT_BG_COLOR=0x2600a86b

  export TEXT_COLOR=0xff161b22
  export MUTED_COLOR=0xff4b5563
  export APPLE_LOGO_COLOR="$MUTED_COLOR"
  export DIM_COLOR=0xff9aa4b0
  export ACTIVE_TEXT_COLOR=0xffffffff
fi
