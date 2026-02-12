#!/bin/bash

# Triggered by udev when a mouse is connected.
# Runs via systemd-run as root, so we use sudo -u to access the X session.

sleep 3  # wait for X to register the input device

USER=$(loginctl list-sessions --no-legend | awk '$5 ~ /tty[0-9]+/ && $6 == "active" {print $3; exit}')
if [ -z "$USER" ]; then
    logger "natural-scroll: no active graphical session found"
    exit 1
fi
HOME_DIR=$(getent passwd "$USER" | cut -d: -f6)
DISPLAY=:0
XAUTHORITY=$HOME_DIR/.Xauthority
export DISPLAY XAUTHORITY

run_as_user() {
    sudo -u "$USER" env DISPLAY="$DISPLAY" XAUTHORITY="$XAUTHORITY" "$@"
}

for device in "Logitech Wireless Mouse MX Master 3" "DaKai 2.4G RX Mouse"; do
    mouseid=$(run_as_user xinput --list 2>/dev/null | grep "$device" | sed -E 's/.*id=([0-9]+).*/\1/' | head -n1)
    if [ -n "$mouseid" ]; then
        run_as_user xinput --set-prop "$mouseid" 'libinput Natural Scrolling Enabled' 1
        logger "natural-scroll: set for $device (id=$mouseid)"
    fi
done
