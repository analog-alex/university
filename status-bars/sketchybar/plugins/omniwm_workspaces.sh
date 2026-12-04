#!/usr/bin/env bash

export PATH="/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:$PATH"
export LANG="en_US.UTF-8"
export LC_ALL="en_US.UTF-8"

source "$HOME/.config/sketchybar/colors.sh"
source "$HOME/.config/sketchybar/plugins/icon_map.sh"

WS_JSON="$(omniwmctl query workspaces --json 2>/dev/null)" || exit 0
[ -z "$WS_JSON" ] && exit 0
WIN_JSON="$(omniwmctl query windows --json 2>/dev/null)" || WIN_JSON='{"result":{"payload":{"windows":[]}}}'

args=()
active_layout=""

while IFS=$'\t' read -r name display_name focused current layout apps_joined; do
  [ -z "$name" ] && continue

  icon_strip=""
  if [ -n "$apps_joined" ]; then
    IFS='|' read -ra app_list <<< "$apps_joined"
    for app in "${app_list[@]}"; do
      [ -z "$app" ] && continue
      __icon_map "$app"
      if [ -n "$icon_strip" ]; then
        icon_strip="${icon_strip} ${icon_result}"
      else
        icon_strip="${icon_result}"
      fi
    done
  fi

  is_active=0
  if [ "$focused" = "true" ] || [ "$current" = "true" ]; then
    is_active=1
    active_layout="$layout"
  fi

  if [ "$is_active" -eq 1 ]; then
    if [ -n "$icon_strip" ]; then
      args+=(
        --set "workspace.${name}"
        icon="${display_name}"
        icon.color="$ACCENT_COLOR"
        icon.padding_left=8
        icon.padding_right=5
        label="${icon_strip}"
        label.drawing=on
        label.color="$TEXT_COLOR"
        label.padding_left=3
        label.padding_right=8
        padding_left=3
        padding_right=3
        background.drawing=on
        background.color="$ACCENT_BG_COLOR"
        background.border_color="$ACCENT_COLOR"
      )
    else
      args+=(
        --set "workspace.${name}"
        icon="${display_name}"
        icon.color="$ACCENT_COLOR"
        icon.padding_left=8
        icon.padding_right=8
        label=""
        label.drawing=off
        padding_left=3
        padding_right=3
        background.drawing=on
        background.color="$ACCENT_BG_COLOR"
        background.border_color="$ACCENT_COLOR"
      )
    fi
  elif [ -n "$icon_strip" ]; then
    args+=(
      --set "workspace.${name}"
      icon="${display_name}"
      icon.color="$TEXT_COLOR"
      icon.padding_left=8
      icon.padding_right=5
      label="${icon_strip}"
      label.drawing=on
      label.color="$MUTED_COLOR"
      label.padding_left=3
      label.padding_right=8
      padding_left=3
      padding_right=3
      background.drawing=on
      background.color="$SPACE_BG_COLOR"
      background.border_color="$SPACE_BORDER_COLOR"
    )
  else
    args+=(
      --set "workspace.${name}"
      icon="${display_name}"
      icon.color="$DIM_COLOR"
      icon.padding_left=6
      icon.padding_right=6
      label=""
      label.drawing=off
      padding_left=2
      padding_right=2
      background.drawing=off
      background.border_color=0x00000000
    )
  fi
done < <(
  jq -nr --argjson ws "$WS_JSON" --argjson win "$WIN_JSON" '
    ($win.result.payload.windows // []
      | map(select(.workspace.rawName != null and .app.name != null))
      | group_by(.workspace.rawName)
      | map({
          key: .[0].workspace.rawName,
          value: ([.[].app.name] | reduce .[] as $a ([]; if index($a) then . else . + [$a] end))
        })
      | from_entries) as $apps
    | $ws.result.payload.workspaces[]?
    | [
        .rawName,
        (.displayName // .rawName),
        (.isFocused | tostring),
        (.isCurrent | tostring),
        (.layout // "niri"),
        (($apps[.rawName] // []) | join("|"))
      ] | @tsv
  '
)

if [ -n "$active_layout" ]; then
  if [ "$active_layout" = "dwindle" ]; then
    layout_icon=""
  else
    layout_icon="󰕰"
  fi
  args+=(
    --set layout
    icon="$layout_icon"
    label="$active_layout"
  )
fi

if [ "${#args[@]}" -gt 0 ]; then
  sketchybar "${args[@]}"
fi