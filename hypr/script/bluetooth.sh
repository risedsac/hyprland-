#!/bin/env bash
case "$1" in
off)
  bluetoothctl power off
  ;;
on)
  bluetoothctl power on
  ;;
esac
#brightnessctl -sd platform::kbd_backlight set 0

hyprlock
bluetoothctl power on
#brightnessctl -rd platform::kbd_backlight
