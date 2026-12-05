#!/usr/bin/env bash

PIN_FILE="${XDG_DATA_HOME:-$HOME/.local/share}/clipboard-pins.db"
mkdir -p "$(dirname "$PIN_FILE")"
touch "$PIN_FILE"

CLEAR_LABEL="🗑️  Clear All History"
PIN_ACTION_LABEL="📌 Pin an Item..."
UNPIN_ACTION_LABEL="📍 Unpin an Item..."

if [ "$1" = "wipe" ] || [ "$1" = "clear" ]; then
    cliphist wipe
    wl-copy -c
    notify-send -a "Clipboard" -i edit-clear "Clipboard Cleared" "History wiped (pinned items kept)" -t 1500
    exit 0
fi

# Build pinned menu lines: "📌 <preview>\t<hash>" (fuzzel displays everything, we match by hash or line)
get_pinned_menu() {
    while IFS=$'\t' read -r hash preview _b64; do
        [ -z "$hash" ] && continue
        printf "📌 %s [%s]\n" "$preview" "$hash"
    done < "$PIN_FILE"
}

pin_item() {
    local history_items
    history_items=$(cliphist list)
    if [ -z "$history_items" ]; then
        notify-send -a "Clipboard" -i edit-copy "Clipboard Empty" "No history items to pin" -t 1200
        exit 0
    fi

    local target
    target=$(printf "%s\n" "$history_items" | fuzzel --dmenu \
        --prompt "📌 Pin Item: " \
        --placeholder "Select item to pin..." \
        --width 55 \
        --lines 12)
    [ -z "$target" ] && exit 0

    local tmp_content
    tmp_content=$(mktemp)
    trap 'rm -f "$tmp_content"' RETURN
    printf "%s\n" "$target" | cliphist decode > "$tmp_content"

    local hash
    hash=$(sha256sum "$tmp_content" | cut -c1-8)

    if grep -q "^${hash}	" "$PIN_FILE"; then
        notify-send -a "Clipboard" -i emblem-favorite "Already Pinned" "This item is already in your pins" -t 1200
        exit 0
    fi

    local preview
    # Extract preview from cliphist list line (after the first tab), sanitize tabs/newlines
    preview=$(printf "%s" "$target" | cut -f2- | tr '\t\n' '  ' | cut -c1-80)
    [ -z "$preview" ] && preview="[Binary / Image]"

    local b64
    b64=$(base64 -w 0 "$tmp_content")

    printf "%s\t%s\t%s\n" "$hash" "$preview" "$b64" >> "$PIN_FILE"
    notify-send -a "Clipboard" -i emblem-favorite "Pinned" "$preview" -t 1500
}

unpin_item() {
    local pinned_menu
    pinned_menu=$(get_pinned_menu)
    if [ -z "$pinned_menu" ]; then
        notify-send -a "Clipboard" -i edit-copy "No Pins" "No pinned items to remove" -t 1200
        exit 0
    fi

    local target
    target=$(printf "%s\n" "$pinned_menu" | fuzzel --dmenu \
        --prompt "📍 Unpin Item: " \
        --placeholder "Select item to unpin..." \
        --width 55 \
        --lines 12)
    [ -z "$target" ] && exit 0

    local hash
    hash=$(printf "%s" "$target" | sed -n 's/.*\[\([a-f0-9]\{8\}\)\]$/\1/p')
    if [ -n "$hash" ]; then
        grep -v "^${hash}	" "$PIN_FILE" > "${PIN_FILE}.tmp" || true
        mv "${PIN_FILE}.tmp" "$PIN_FILE"
        notify-send -a "Clipboard" -i edit-delete "Unpinned" "Removed from pinned items" -t 1500
    fi
}

items=$(cliphist list)
pinned_menu=$(get_pinned_menu)

if [ -z "$items" ] && [ -z "$pinned_menu" ]; then
    notify-send -a "Clipboard" -i edit-copy "Clipboard Empty" "No items in history or pins" -t 1200
    exit 0
fi

# Assemble menu: pinned items -> actions -> history
menu=""
[ -n "$pinned_menu" ] && menu+="${pinned_menu}"$'\n'
menu+="${PIN_ACTION_LABEL}"$'\n'
[ -n "$pinned_menu" ] && menu+="${UNPIN_ACTION_LABEL}"$'\n'
[ -n "$items" ] && menu+="${CLEAR_LABEL}"$'\n'"${items}"

selection=$(printf "%s" "$menu" | fuzzel --dmenu \
    --prompt "󰅌 Clipboard: " \
    --placeholder "Search, select, or pin..." \
    --width 55 \
    --lines 14)

[ -z "$selection" ] && exit 0

case "$selection" in
    "$PIN_ACTION_LABEL")
        pin_item
        ;;
    "$UNPIN_ACTION_LABEL")
        unpin_item
        ;;
    "$CLEAR_LABEL")
        cliphist wipe
        wl-copy -c
        notify-send -a "Clipboard" -i edit-clear "Clipboard Cleared" "History wiped (pinned items kept)" -t 1500
        ;;
    📌*)
        hash=$(printf "%s" "$selection" | sed -n 's/.*\[\([a-f0-9]\{8\}\)\]$/\1/p')
        if [ -n "$hash" ]; then
            b64=$(awk -F'\t' -v h="$hash" '$1 == h {print $3; exit}' "$PIN_FILE")
            if [ -n "$b64" ]; then
                printf "%s" "$b64" | base64 -d | wl-copy
            fi
        fi
        ;;
    *)
        printf "%s\n" "$selection" | cliphist decode | wl-copy
        ;;
esac
