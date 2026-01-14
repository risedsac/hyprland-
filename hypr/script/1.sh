#!/usr/bin/env bash
set -euo pipefail

WALLDIR="/home/wzt/.config/hypr/wallpaper/"
THUMBDIR="/home/wzt/.config/hypr/.thumbs"

TRANS_TYPE="wave"
TRANS_DURATION=3
TRANS_FPS=90

#======== 1. 搜集壁纸（按“人类顺序”排序） =========

mapfile -t WALLS_FULL < <(
  find "$WALLDIR" -maxdepth 1 -type f \
    -iregex '.*\.\(jpg\|jpeg\|png\|gif\|webp\)$' |
    awk -F/ '{print $NF "\t" $0}' |
    sort -V |
    cut -f2-
)

mapfile -t WALLS_NAME < <(
  for f in "${WALLS_FULL[@]}"; do
    basename "$f"
  done
)
#======== 2. fuzzel + 已有缩略图选择 =========
SEL_NAME=$(
  for name in "${WALLS_NAME[@]}"; do
    thumb="$THUMBDIR/${name%.*}.png"
    printf "%s\0icon\x1f%s\n" "$name" "$thumb"
  done | fuzzel --dmenu --prompt '壁纸：' --config /home/wzt/.config/hypr/script/config/config.ini
) || exit 0 # ESC / Ctrl-C

#======== 3. 反查完整路径 =========
for idx in "${!WALLS_NAME[@]}"; do
  [[ ${WALLS_NAME[$idx]} == "$SEL_NAME" ]] && SEL_FULL=${WALLS_FULL[$idx]} && break
done

[[ -n ${SEL_FULL:-} ]] || {
  notify-send "wallpick" "未找到对应文件" -u critical
  exit 1
}

#======== 4. 应用壁纸 =========
if [[ -n $TRANS_TYPE ]]; then
  swww img "$SEL_FULL" \
    --transition-type "$TRANS_TYPE" \
    --transition-duration "$TRANS_DURATION" \
    --transition-fps "$TRANS_FPS"
else
  swww img "$SEL_FULL"
fi

waypaper --set-image "$SEL_FULL" 2>/dev/null || true
