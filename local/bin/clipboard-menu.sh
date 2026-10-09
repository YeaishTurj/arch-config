#!/usr/bin/env bash

CLEAR_LABEL="🗑️  Clear All History"

if [ "$1" = "wipe" ] || [ "$1" = "clear" ]; then
    cliphist wipe
    wl-copy -c
    notify-send -a "Clipboard" -i edit-clear "Clipboard Cleared" "History wiped successfully" -t 1500
    exit 0
fi

items=$(cliphist list)

if [ -z "$items" ]; then
    notify-send -a "Clipboard" -i edit-copy "Clipboard Empty" "No items in history" -t 1200
    exit 0
fi

selection=$(printf "%s\n%s" "$CLEAR_LABEL" "$items" | fuzzel --dmenu \
    --prompt "󰅌 Clipboard: " \
    --placeholder "Search or clear..." \
    --width 55 \
    --lines 12)

[ -z "$selection" ] && exit 0

if [ "$selection" = "$CLEAR_LABEL" ]; then
    cliphist wipe
    wl-copy -c
    notify-send -a "Clipboard" -i edit-clear "Clipboard Cleared" "History wiped successfully" -t 1500
else
    printf "%s\n" "$selection" | cliphist decode | wl-copy
fi
