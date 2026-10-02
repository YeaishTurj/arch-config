#!/bin/sh

pidof hyprlock >/dev/null || hyprlock &

sleep 1

systemctl hibernate
