#!/usr/bin/env bash

# Select OmniWM's own Settings command (⌘,) without sending keys to the front app.
/usr/bin/osascript <<'APPLESCRIPT' || exec /opt/homebrew/bin/omniwmctl command open-menu-anywhere
tell application "System Events" to tell (first application process whose bundle identifier is "com.barut.OmniWM")
    set appMenu to menu 1 of menu bar item 2 of menu bar 1
    repeat with entry in menu items of appMenu
        set shortcut to ""
        try
            set shortcut to value of attribute "AXMenuItemCmdChar" of entry
        end try
        if shortcut is "," then
            click entry
            return
        end if
    end repeat
    error "No Settings menu item"
end tell
APPLESCRIPT
