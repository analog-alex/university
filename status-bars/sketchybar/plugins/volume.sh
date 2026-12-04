#!/usr/bin/env bash

export PATH="/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:$PATH"
export LANG="en_US.UTF-8"
export LC_ALL="en_US.UTF-8"

get_volume_state() {
  osascript -e 'set v to get volume settings' -e '(output volume of v as string) & "," & (output muted of v as string)' 2>/dev/null
}

render_volume() {
  local vol="$1"
  local muted="$2"
  local icon label

  if [ "$muted" = "true" ] || [ "${vol:-0}" -eq 0 ]; then
    icon="󰖁"
    label="mute"
  elif [ "$vol" -ge 60 ]; then
    icon="󰕾"
    label="${vol}%"
  elif [ "$vol" -ge 30 ]; then
    icon="󰖀"
    label="${vol}%"
  else
    icon="󰕿"
    label="${vol}%"
  fi

  sketchybar \
    --set volume icon="$icon" label="$label" \
    --set volume.slider slider.percentage="${vol:-0}"
}

case "$SENDER" in
  "volume_change")
    VOL="$INFO"
    STATE="$(get_volume_state)"
    MUTED="${STATE#*,}"
    [ -z "$VOL" ] && VOL="${STATE%,*}"
    render_volume "$VOL" "$MUTED"
    ;;
  "mouse.scrolled")
    DELTA="${SCROLL_DELTA:-0}"
    STATE="$(get_volume_state)"
    CUR="${STATE%,*}"
    if [ "$DELTA" -gt 0 ] 2>/dev/null; then
      NEXT=$((CUR + 5))
      [ "$NEXT" -gt 100 ] && NEXT=100
    else
      NEXT=$((CUR - 5))
      [ "$NEXT" -lt 0 ] && NEXT=0
    fi
    osascript -e "set volume output muted false" -e "set volume output volume $NEXT" >/dev/null 2>&1
    render_volume "$NEXT" "false"
    ;;
  "mouse.exited.global")
    sketchybar --set volume popup.drawing=off
    ;;
  *)
    STATE="$(get_volume_state)"
    VOL="${STATE%,*}"
    MUTED="${STATE#*,}"
    render_volume "${VOL:-0}" "${MUTED:-false}"
    ;;
esac
