#!/usr/bin/env bash

export PATH="/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:$PATH"
export LANG="en_US.UTF-8"
export LC_ALL="en_US.UTF-8"

source "$HOME/.config/sketchybar/colors.sh"

sketchybar \
  --bar color="$BAR_COLOR" \
        border_color="$BAR_BORDER_COLOR" \
  --default icon.color="$ACCENT_COLOR" \
            label.color="$TEXT_COLOR" \
  --set apple icon.color="$APPLE_LOGO_COLOR" \
              popup.background.color="$POPUP_BG_COLOR" \
              popup.background.border_color="$BAR_BORDER_COLOR" \
  --set '/apple\..*/' icon.color="$ACCENT_COLOR" \
                      label.color="$TEXT_COLOR" \
  --set omniwm_settings icon.color="$MUTED_COLOR" \
                        background.color="$ITEM_BG_COLOR" \
                        background.border_color="$ITEM_BORDER_COLOR" \
  --set layout icon.color="$ACCENT_COLOR" \
               label.color="$ACCENT_COLOR" \
               background.color="$ACCENT_BG_COLOR" \
               background.border_color="$BAR_BORDER_COLOR" \
  --set front_app icon.color="$MUTED_COLOR" \
                  label.color="$TEXT_COLOR" \
                  background.color="$ITEM_BG_COLOR" \
  --set volume icon.color="$ACCENT_COLOR" \
               label.color="$TEXT_COLOR" \
               background.color="$ITEM_BG_COLOR" \
               background.border_color="$ITEM_BORDER_COLOR" \
               popup.background.color="$POPUP_BG_COLOR" \
               popup.background.border_color="$BAR_BORDER_COLOR" \
  --set volume.slider slider.highlight_color="$ACCENT_COLOR" \
                      slider.background.color="$SLIDER_TRACK_COLOR" \
  --set gap icon.color="$ACCENT_COLOR" \
            label.color="$MUTED_COLOR" \
            background.color="$ITEM_BG_COLOR" \
            background.border_color="$ITEM_BORDER_COLOR" \
  --set sysinfo_bracket background.color="$ITEM_BG_COLOR" \
                        background.border_color="$ITEM_BORDER_COLOR" \
  --set '/sysinfo\.divider\..*/' background.color="$ITEM_BORDER_COLOR" \
  --set '/sys_.*/' icon.color="$ACCENT_COLOR" \
                   label.color="$TEXT_COLOR" \
  --set clock icon.color="$ACCENT_COLOR" \
              label.color="$TEXT_COLOR" \
              background.color="$ITEM_BG_COLOR" \
              background.border_color="$ITEM_BORDER_COLOR"

# Repaint all workspace items with the active Light/Dark palette
"$HOME/.config/sketchybar/plugins/omniwm_workspaces.sh"

if [ "$(sketchybar --query volume | jq -r '.popup.drawing')" = "on" ]; then
  "$HOME/.config/sketchybar/plugins/volume_popup.sh" repaint
fi
