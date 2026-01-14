#!/bin/env bash
a=$(playerctl status)
b="Playing"
c="Paused"
d="Stopped"
if [ "$a" = "$b" ]; then
  playerctl play-pause
  notify-send "Music stop"
elif [ "$a" = "$c" ]; then
  playerctl play-pause
  notify-send "Music continue"
else
  notify-send "NO music is playing"
fi
