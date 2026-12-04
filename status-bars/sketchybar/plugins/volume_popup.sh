#!/usr/bin/env bash

export PATH="/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:$PATH"
export LANG="en_US.UTF-8"
export LC_ALL="en_US.UTF-8"

source "$HOME/.config/sketchybar/colors.sh"

ACTION="${1:-toggle}"

# Handle device selection actions
if [ "$ACTION" = "set-output" ] && [ -n "$2" ]; then
  SwitchAudioSource -t output -s "$2" >/dev/null 2>&1
  ACTION="refresh"
elif [ "$ACTION" = "set-input" ] && [ -n "$2" ]; then
  SwitchAudioSource -t input -s "$2" >/dev/null 2>&1
  ACTION="refresh"
elif [ "$ACTION" = "slider" ]; then
  case "$SENDER" in
    mouse.entered) sketchybar --animate sin 6 --set volume.slider slider.background.height=9 ;;
    mouse.exited)  sketchybar --animate sin 6 --set volume.slider slider.background.height=7 ;;
    mouse.clicked)
      [[ "$PERCENTAGE" =~ ^[0-9]+$ ]] || exit 0
      osascript -e "set volume output muted false" -e "set volume output volume $PERCENTAGE" >/dev/null 2>&1
      "$HOME/.config/sketchybar/plugins/volume.sh"
      ;;
  esac
  exit 0
elif [ "$ACTION" = "settings-hover" ]; then
  case "$SENDER" in
    mouse.entered) sketchybar --set "$NAME" background.color="$ACCENT_BG_COLOR" background.border_color="$BAR_BORDER_COLOR" ;;
    mouse.exited)  sketchybar --set "$NAME" background.color="$ITEM_BG_COLOR" background.border_color="$ITEM_BORDER_COLOR" ;;
  esac
  exit 0
fi

# Check current popup visibility when toggling
if [ "$ACTION" = "toggle" ]; then
  DRAWING="$(sketchybar --query volume | jq -r '.popup.drawing')"
  if [ "$DRAWING" = "on" ]; then
    sketchybar --set volume popup.drawing=off
    exit 0
  fi
fi

STATE="$(osascript -e 'set v to get volume settings' -e '(output volume of v as string) & "," & (output muted of v as string)' 2>/dev/null)"
VOL="${STATE%,*}"

outputs="$(SwitchAudioSource -a -t output 2>/dev/null)"
inputs="$(SwitchAudioSource -a -t input 2>/dev/null)"
# Allow 7 pt per Geist Mono column, plus room for the checkmark and label padding.
longest_name="$(printf '%s\n' "$outputs" "$inputs" | wc -L)"
content_width=$((7 * longest_name + 44))
(( content_width < 204 )) && content_width=204

args=(
  --set volume.slider
        slider.width="$content_width"
        slider.percentage="${VOL:-0}"
)

menu_icon=(
  icon.width=26
  icon.padding_left=10
  icon.padding_right=4
)

centered_row=(
  width="$content_width"
  align=center
  padding_left=10
  padding_right=10
  icon.padding_left=0
  icon.padding_right=6
  label.padding_left=0
  label.padding_right=0
  icon.font="OpenMono Nerd:Regular:16.0"
  icon.color="$ACCENT_COLOR"
  label.color="$TEXT_COLOR"
  background.drawing=on
)

section_header=(
  "${centered_row[@]}"
  label.font="Geist Mono:Bold:10.5"
  background.height=20
  background.corner_radius=5
  background.color="$ACCENT_BG_COLOR"
)

# Output section header
args+=(
  --add item volume.dev.out_hdr popup.volume
  --set volume.dev.out_hdr
        "${section_header[@]}"
        icon=""
        label="OUTPUT"
)

CUR_OUT="$(SwitchAudioSource -c -t output 2>/dev/null)"
idx=0
while IFS= read -r dev; do
  [ -z "$dev" ] && continue
  if [ "$dev" = "$CUR_OUT" ]; then
    ic=""
    ic_col="$ACCENT_COLOR"
    lb_col="$TEXT_COLOR"
    lb_font="Geist Mono:SemiBold:11.5"
  else
    ic=" "
    ic_col="$MUTED_COLOR"
    lb_col="$MUTED_COLOR"
    lb_font="Geist Mono:Regular:11.5"
  fi
  esc_dev="$(printf '%q' "$dev")"
  args+=(
    --add item "volume.dev.out_${idx}" popup.volume
    --set "volume.dev.out_${idx}"
          "${menu_icon[@]}"
          icon="$ic"
          icon.font="OpenMono Nerd:Regular:14.0"
          icon.color="$ic_col"
          label="$dev"
          label.font="$lb_font"
          label.color="$lb_col"
          label.padding_right=12
          click_script="$HOME/.config/sketchybar/plugins/volume_popup.sh set-output $esc_dev"
  )
  idx=$((idx + 1))
done <<< "$outputs"

# Input section header
args+=(
  --add item volume.dev.in_hdr popup.volume
  --set volume.dev.in_hdr
        "${section_header[@]}"
        icon=""
        label="INPUT"
)

CUR_IN="$(SwitchAudioSource -c -t input 2>/dev/null)"
idx=0
while IFS= read -r dev; do
  [ -z "$dev" ] && continue
  if [ "$dev" = "$CUR_IN" ]; then
    ic=""
    ic_col="$ACCENT_COLOR"
    lb_col="$TEXT_COLOR"
    lb_font="Geist Mono:SemiBold:11.5"
  else
    ic=" "
    ic_col="$MUTED_COLOR"
    lb_col="$MUTED_COLOR"
    lb_font="Geist Mono:Regular:11.5"
  fi
  esc_dev="$(printf '%q' "$dev")"
  args+=(
    --add item "volume.dev.in_${idx}" popup.volume
    --set "volume.dev.in_${idx}"
          "${menu_icon[@]}"
          icon="$ic"
          icon.font="OpenMono Nerd:Regular:14.0"
          icon.color="$ic_col"
          label="$dev"
          label.font="$lb_font"
          label.color="$lb_col"
          label.padding_right=12
          click_script="$HOME/.config/sketchybar/plugins/volume_popup.sh set-input $esc_dev"
  )
  idx=$((idx + 1))
done <<< "$inputs"

# Sound Settings shortcut at the bottom
args+=(
  --add item volume.dev.settings popup.volume
  --set volume.dev.settings
        "${centered_row[@]}"
        icon=""
        label="Sound Settings…"
        label.font="Geist Mono:Medium:11.5"
        background.height=25
        background.corner_radius=7
        background.color="$ITEM_BG_COLOR"
        background.border_width=1
        background.border_color="$ITEM_BORDER_COLOR"
        script="$HOME/.config/sketchybar/plugins/volume_popup.sh settings-hover"
        click_script="open 'x-apple.systempreferences:com.apple.Sound-Settings.extension'; sketchybar --set volume popup.drawing=off"
  --subscribe volume.dev.settings mouse.entered mouse.exited
)

args+=(
  --set volume
        popup.background.color="$POPUP_BG_COLOR"
        popup.background.border_color="$BAR_BORDER_COLOR"
)
if [ "$ACTION" != "repaint" ]; then
  args+=(popup.drawing=on)
fi

# Replace the previous rows only once their replacements are ready.
sketchybar --remove '/volume\.dev\..*/' >/dev/null
sketchybar "${args[@]}"

# Sync bar volume display after output switch
if [ "$ACTION" = "refresh" ]; then
  "$HOME/.config/sketchybar/plugins/volume.sh"
fi
