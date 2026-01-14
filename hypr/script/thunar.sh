#!/bin/sh
# 文件 ~/bin/foot-term
# 把 Thunar 传来的 "-e 命令 参数..." 转成 foot 能接受的格式
exec foot sh -c "$*"
