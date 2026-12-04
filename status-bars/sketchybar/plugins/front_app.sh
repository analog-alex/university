#!/usr/bin/env bash

export PATH="/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:$PATH"
export LANG="en_US.UTF-8"
export LC_ALL="en_US.UTF-8"

APP=""
BUNDLE_ID=""

OMNI_LINE="$(omniwmctl query focused-window --json 2>/dev/null | jq -r '[.result.payload.window.app.name // "", .result.payload.window.app.bundleId // ""] | @tsv')"
IFS=$'\t' read -r OMNI_APP OMNI_BUNDLE <<< "$OMNI_LINE"

if [ "$SENDER" = "front_app_switched" ] && [ -n "$INFO" ]; then
  APP="$INFO"
  if [ "$INFO" = "$OMNI_APP" ] && [ -n "$OMNI_BUNDLE" ]; then
    BUNDLE_ID="$OMNI_BUNDLE"
  fi
elif [ -n "$OMNI_APP" ]; then
  APP="$OMNI_APP"
  BUNDLE_ID="$OMNI_BUNDLE"
fi

if [ -z "$APP" ]; then
  ACTIVE_LINE="$(omniwmctl query active-workspace --json 2>/dev/null | jq -r '[.result.payload.focusedApp.name // "", .result.payload.focusedApp.bundleId // ""] | @tsv')"
  IFS=$'\t' read -r APP BUNDLE_ID <<< "$ACTIVE_LINE"
fi

if [ -z "$APP" ]; then
  sketchybar --set front_app \
    label="Desktop" \
    icon="󰍹" \
    icon.drawing=on \
    icon.width=dynamic \
    icon.padding_left=8 \
    icon.padding_right=5 \
    icon.background.drawing=off \
    icon.background.image.drawing=off
  exit 0
fi

if [ -n "$BUNDLE_ID" ]; then
  ICON_IMG="app.${BUNDLE_ID}"
else
  ICON_IMG="app.${APP}"
fi

sketchybar --set front_app \
  label="$APP" \
  icon="" \
  icon.drawing=on \
  icon.width=dynamic \
  icon.padding_left=7 \
  icon.padding_right=5 \
  icon.background.drawing=on \
  icon.background.image="$ICON_IMG" \
  icon.background.image.scale=0.55 \
  icon.background.image.drawing=on