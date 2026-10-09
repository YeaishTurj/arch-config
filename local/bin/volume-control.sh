#!/usr/bin/env bash

case "$1" in
    up)
        wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 5%+
        ;;
    down)
        wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-
        ;;
    mute)
        wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle
        ;;
    mic-mute)
        wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle
        ;;
esac

vol_output=$(wpctl get-volume @DEFAULT_AUDIO_SINK@)
if echo "$vol_output" | grep -q "MUTED"; then
    notify-send -a "System" -h string:x-canonical-private-synchronous:volume-osd \
        -i audio-volume-muted "Volume" "Muted" -t 800
else
    raw_vol=$(echo "$vol_output" | awk '{print $2}')
    pct=$(awk -v v="$raw_vol" 'BEGIN { printf "%.0f", v * 100 }')
    notify-send -a "System" -h string:x-canonical-private-synchronous:volume-osd \
        -h int:value:"$pct" -i audio-volume-high "Volume" "${pct}%" -t 800
fi
