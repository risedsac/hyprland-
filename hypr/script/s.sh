#!/usr/bin/env bash
set -euo pipefail

WALLDIR="/home/wzt/.config/hypr/wallpaper/"
TRANS_TYPE="wave"
TRANS_DURATION=3
TRANS_FPS=90

#======== 1. 搜集壁纸 =========
mapfile -t WALLS_FULL < <(
  find "$WALLDIR" -type f -iregex '.*\.\(jpg\|jpeg\|png\|gif\|webp\)$' | sort
)
# 纯 bash 实现“数字序”排序（1 2 … 10 11）
mapfile -t WALLS_NAME < <(
  for f in "${WALLS_FULL[@]}"; do basename "$f"; done |
    sort -t . -k1,1n
)

((${#WALLS_FULL[@]})) || {
  notify-send "wallpick" "目录里没找到壁纸" -u critical
  exit 1
}

#======== 2. 简单的文件名选择 =========
# 老版 fuzzel 没有 --preview，我们就先不用预览
SEL_NAME=$(
  printf '%s\n' "${WALLS_NAME[@]}" |
    fuzzel --dmenu --prompt '壁纸：'
) || exit 0 # ESC / Ctrl-C 退出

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
