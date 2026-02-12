#!/bin/bash

# From https://forums.linuxmint.com/viewtopic.php?t=261998
# Enable "natural scrolling" (reverse mouse wheel) in Linux

# also see mac keys:
#  setxkbmap -option altwin:swap_alt_win 
#  gsettings set org.mate.peripherals-keyboard-xkb.kbd options "[]"


# to debug
# set -x
echo "reverse-mouse-scroll"
date

mouseid=$(xinput --list | grep "DaKai 2.4G RX Mouse" | sed -E 's/.*id=([0-9]+).*/\1/' | head -n1)
echo "DaKai" $mouseid
xinput --set-prop $mouseid 'libinput Natural Scrolling Enabled' 1

mouseid=$(xinput --list | grep "Logitech Wireless Mouse MX Master 3" | sed -E 's/.*id=([0-9]+).*/\1/' | head -n1)
echo "Logi" $mouseid
xinput --set-prop $mouseid 'libinput Natural Scrolling Enabled' 1

