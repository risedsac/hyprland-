#!/usr/bin/env bash
set -euo pipefail

WALLDIR="/home/wzt/.config/hypr/wallpaper/"
TRANS_TYPE="wave"
TRANS_DURATION=3
TRANS_FPS=90

# 1. 同时准备“完整路径数组”+ 对应的“文件名数组”
mapfile -t WALLS_FULL < <(
  find "$WALLDIR" -type f -iregex '.*\.\(jpg\|jpeg\|png\|gif\|webp\)$' | sort
)
mapfile -t WALLS_NAME < <(
  printf '%s\n' "${WALLS_FULL[@]}" | xargs -n1 basename | sort
)

((${#WALLS_FULL[@]})) || {
  notify-send "wallpick" "目录里没找到壁纸" -u critical
  exit 1
}

# 2. 只把文件名扔给 fuzzel
SEL_NAME="$(
  printf '%s\n' "${WALLS_NAME[@]}" |
    fuzzel --dmenu --prompt '壁纸：'
)" || exit 0 # ESC / Ctrl-C 退出

# 3. 根据文件名反查完整路径（支持同名文件在不同子目录）
for idx in "${!WALLS_NAME[@]}"; do
  [[ "${WALLS_NAME[$idx]}" == "$SEL_NAME" ]] && SEL_FULL="${WALLS_FULL[$idx]}" && break
done
[[ -n "${SEL_FULL:-}" ]] || {
  notify-send "wallpick" "未找到对应文件" -u critical
  exit 1
}

# 4. 换图
if [[ -n "$TRANS_TYPE" ]]; then
  swww img "$SEL_FULL" \
    --transition-type "$TRANS_TYPE" \
    --transition-duration "$TRANS_DURATION" \
    --transition-fps "$TRANS_FPS"
else
  swww img "$SEL_FULL"
fi

waypaper --set-image "$SEL_FULL" 2>/dev/null || true
