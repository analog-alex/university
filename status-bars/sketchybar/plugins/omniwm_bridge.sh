#!/usr/bin/env bash

export PATH="/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:$PATH"
export LANG="en_US.UTF-8"
export LC_ALL="en_US.UTF-8"

PID_FILE="/tmp/sketchybar-omniwm-bridge.pid"

# Terminate any existing bridge process group cleanly (works because start_new_session=True makes it a PG leader)
if [ -f "$PID_FILE" ]; then
  OLD_PID="$(cat "$PID_FILE" 2>/dev/null)"
  if [ -n "$OLD_PID" ] && [ "$OLD_PID" != "$$" ] && kill -0 "$OLD_PID" 2>/dev/null; then
    kill -TERM -- "-$OLD_PID" 2>/dev/null || {
      pkill -P "$OLD_PID" 2>/dev/null || true
      kill -TERM "$OLD_PID" 2>/dev/null || true
    }
    sleep 0.1
  fi
fi

echo "$$" > "$PID_FILE"

cleanup() {
  trap - EXIT TERM INT
  if [ -f "$PID_FILE" ] && [ "$(cat "$PID_FILE" 2>/dev/null)" = "$$" ]; then
    rm -f "$PID_FILE"
  fi
  pkill -P "$$" 2>/dev/null || true
  exit 0
}
trap cleanup EXIT TERM INT

while pgrep -x sketchybar >/dev/null 2>&1; do
  omniwmctl subscribe active-workspace,focus,layout-changed,windows-changed,display-changed \
    --no-send-initial \
    --reconnect \
    --format ndjson 2>/dev/null | while IFS= read -r line; do
      [ -z "$line" ] && continue
      if ! pgrep -x sketchybar >/dev/null 2>&1; then
        exit 0
      fi
      # Only process event frames (subscribe ack has no "channel" key)
      case "$line" in
        *'"channel"'*)
          case "$line" in
            *'"active-workspace"'*|*'"windows-changed"'*|*'"display-changed"'*)
              sketchybar --trigger omniwm_workspace_change
              ;;
            *'"layout-changed"'*)
              sketchybar --trigger omniwm_layout_change
              ;;
            *'"focus"'*)
              sketchybar --trigger omniwm_focus_change
              ;;
          esac
          ;;
      esac
    done
  sleep 2 &
  wait $!
done