#!/bin/zsh
# 双击后打开终端，并进入本脚本所在目录。
cd -- "$(dirname -- "$0")" || exit 1
exec /bin/zsh -l
