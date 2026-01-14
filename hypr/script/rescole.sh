#!/bin/env bash

while true; do
math1=$(pidof mpvpaper)
math2=$(ps -p $math1 -o rss | sed 's/RSS//')

if (( $math2 > 614400 ));then
    pkill -x mpvpaper
    mpvpaper -f -o "--no-audio --loop-playlist shuffle --vf='scale=2560:1600:force_original_aspect_ratio=increase,crop=2560:1600' --hwdec=auto --vo=gpu-next --no-cache --demuxer-max-bytes=32MiB --demuxer-max-back-bytes=0 --framerate=30 --geometry=2560x1600 --opengl-pbo=no" ALL ~/.config/hypr/wallpaper/2.mp4 &
    notify-send "mpvpaper" "壁纸已经重新启动"
fi
    sleep 30
done
   
