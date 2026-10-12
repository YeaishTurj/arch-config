#!/usr/bin/env bash
# ==============================================================================
# Wi-Fi Manager Menu using Fuzzel and NetworkManager (nmcli)
# ==============================================================================

set -eo pipefail

TOGGLE_OPTION="󰖩  Toggle Wi-Fi (On/Off)"
DISCONNECT_OPTION="󰤭  Disconnect Current Wi-Fi"

# Check if Wi-Fi is enabled
WIFI_STATUS=$(nmcli -fields WIFI g)

if echo "$WIFI_STATUS" | grep -q "disabled"; then
  CHOICE=$(printf "󰖩  Turn Wi-Fi On\n" | fuzzel --dmenu --prompt "󰤭 Wi-Fi Disabled > " --width 35 --lines 2)
  if [ -n "$CHOICE" ]; then
    nmcli radio wifi on
    notify-send -a "Wi-Fi" "Wi-Fi Enabled" "Scanning for networks..."
  fi
  exit 0
fi

# Rescan and get available networks
notify-send -t 1200 -a "Wi-Fi" "Scanning Wi-Fi..." "Fetching available networks..."
nmcli device wifi rescan 2>/dev/null || true

# Format networks for Fuzzel:
# Clean empty SSIDs, show [connected] status and signal strength
NETWORKS=$(nmcli --colors no -f IN-USE,SSID,BARS,SECURITY device wifi list | \
  awk -F'  +' '
    NR==1 {next}
    $2 != "--" && $2 != "" {
      inuse = ($1 == "*" ? "✓ " : "  ")
      ssid = $2
      bars = $3
      sec = ($4 != "" ? $4 : "Open")
      printf "%s%-26s %s  (%s)\n", inuse, ssid, bars, sec
    }
  ' | sort -u -k1,1 -k2,2)

MENU=$(printf "%s\n%s\n%s" "$DISCONNECT_OPTION" "$TOGGLE_OPTION" "$NETWORKS")

SELECTED=$(echo "$MENU" | fuzzel --dmenu --prompt "󰤨 Wi-Fi > " --placeholder "Select a network..." --width 50 --lines 12)

[ -z "$SELECTED" ] && exit 0

if [ "$SELECTED" = "$TOGGLE_OPTION" ]; then
  nmcli radio wifi off
  notify-send -a "Wi-Fi" "Wi-Fi Disabled"
  exit 0
elif [ "$SELECTED" = "$DISCONNECT_OPTION" ]; then
  ACTIVE_CON=$(nmcli -t -f TYPE,NAME connection show --active | grep "^802-11-wireless:" | cut -d: -f2 | head -n1)
  if [ -n "$ACTIVE_CON" ]; then
    nmcli connection down id "$ACTIVE_CON"
    notify-send -a "Wi-Fi" "Disconnected" "Disconnected from $ACTIVE_CON"
  fi
  exit 0
fi

# Extract selected SSID (remove checkmark and clean trailing details)
SSID=$(echo "$SELECTED" | sed -E 's/^[✓ ]+//; s/\s+▂.*$//' | xargs)

[ -z "$SSID" ] && exit 0

# Check if network requires a password or is already known
KNOWN=$(nmcli -t -f NAME connection show | grep -Fx "$SSID" || true)

if [ -n "$KNOWN" ]; then
  notify-send -a "Wi-Fi" "Connecting..." "Connecting to known network <b>$SSID</b>"
  if nmcli connection up id "$SSID"; then
    notify-send -a "Wi-Fi" "Connected" "Successfully connected to <b>$SSID</b>"
  else
    notify-send -u critical -a "Wi-Fi" "Connection Failed" "Could not connect to $SSID"
  fi
else
  # Prompt for password via Fuzzel password mode
  PASSWORD=$(fuzzel --dmenu --password --prompt "󰌾 Password for $SSID: " --width 45 --lines 1)
  if [ -n "$PASSWORD" ]; then
    notify-send -a "Wi-Fi" "Connecting..." "Connecting to <b>$SSID</b>"
    if nmcli device wifi connect "$SSID" password "$PASSWORD"; then
      notify-send -a "Wi-Fi" "Connected" "Successfully connected to <b>$SSID</b>"
    else
      notify-send -u critical -a "Wi-Fi" "Connection Failed" "Failed to connect to $SSID. Check password."
    fi
  fi
fi
