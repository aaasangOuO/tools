#!/usr/bin/env bash
set -euo pipefail

INTERVAL=0.8
STEPS=4
DURATION=0
WINDOW_NAME=""

usage() {
  cat <<'USAGE'
Ubuntu 浏览器自动下滑工具（基于 xdotool）

用法:
  ./auto_scroll.sh [选项]

选项:
  -i, --interval <秒>     每次下滑间隔，默认 0.8
  -s, --steps <次数>      每次下滑滚轮步数，默认 4
  -d, --duration <秒>     运行总时长；0 表示一直运行，默认 0
  -w, --window <关键字>   按窗口标题关键字自动激活浏览器窗口
  -h, --help              显示帮助

示例:
  ./auto_scroll.sh
  ./auto_scroll.sh -i 1.2 -s 6
  ./auto_scroll.sh -w "Firefox" -d 30
USAGE
}

require_cmd() {
  if ! command -v "$1" >/dev/null 2>&1; then
    echo "缺少依赖: $1" >&2
    echo "请先安装: sudo apt install xdotool" >&2
    exit 1
  fi
}

is_number() {
  [[ "$1" =~ ^[0-9]+([.][0-9]+)?$ ]]
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    -i|--interval)
      [[ $# -lt 2 ]] && { echo "--interval 缺少参数" >&2; exit 1; }
      INTERVAL="$2"
      shift 2
      ;;
    -s|--steps)
      [[ $# -lt 2 ]] && { echo "--steps 缺少参数" >&2; exit 1; }
      STEPS="$2"
      shift 2
      ;;
    -d|--duration)
      [[ $# -lt 2 ]] && { echo "--duration 缺少参数" >&2; exit 1; }
      DURATION="$2"
      shift 2
      ;;
    -w|--window)
      [[ $# -lt 2 ]] && { echo "--window 缺少参数" >&2; exit 1; }
      WINDOW_NAME="$2"
      shift 2
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "未知参数: $1" >&2
      usage
      exit 1
      ;;
  esac
done

require_cmd xdotool

if ! is_number "$INTERVAL"; then
  echo "interval 必须是数字: $INTERVAL" >&2
  exit 1
fi

if ! [[ "$STEPS" =~ ^[0-9]+$ ]] || [[ "$STEPS" -le 0 ]]; then
  echo "steps 必须是正整数: $STEPS" >&2
  exit 1
fi

if ! is_number "$DURATION"; then
  echo "duration 必须是数字: $DURATION" >&2
  exit 1
fi

if [[ -n "$WINDOW_NAME" ]]; then
  mapfile -t matches < <(xdotool search --name "$WINDOW_NAME" 2>/dev/null || true)
  if [[ "${#matches[@]}" -eq 0 ]]; then
    echo "未找到窗口: $WINDOW_NAME" >&2
    exit 1
  fi
  xdotool windowactivate "${matches[0]}"
  sleep 0.2
fi

echo "开始自动下滑... 按 Ctrl+C 停止"
start_time=$(date +%s.%N)

while true; do
  for ((i=0; i<STEPS; i++)); do
    xdotool click 5
  done

  if [[ "$DURATION" != "0" ]]; then
    now=$(date +%s.%N)
    if awk -v s="$start_time" -v n="$now" -v d="$DURATION" "BEGIN { exit !((n-s) >= d) }"; then
      echo "已达到设定时长 ${DURATION}s，结束。"
      break
    fi
  fi

  sleep "$INTERVAL"
done
