#!/usr/bin/env bash

case "$1" in
    up)
        brightnessctl -e4 -n2 set 5%+
        ;;
    down)
        brightnessctl -e4 -n2 set 5%-
        ;;
esac

raw_pct=$(brightnessctl -e4 -m | cut -d',' -f4 | tr -d '%')
notify-send -a "System" -h string:x-canonical-private-synchronous:brightness-osd \
    -h int:value:"$raw_pct" -i display-brightness "Brightness" "${raw_pct}%" -t 800
