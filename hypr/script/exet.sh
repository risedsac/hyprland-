#!/bin/env bash
CHOICE=$(echo -e "no\nyes" | fuzzel --dmenu --prompt "really exit hyprland " -i)
if [ "$CHOICE" = "yes" ]; then
  hyprctl dispatch exit
fi
