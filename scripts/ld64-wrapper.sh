#!/bin/bash
# 修正 clang (Linux host) 交叉链接 Apple target 时漏传的 Mach-O 参数。
# 由 CI 复制到 Theos toolchain bin 下，作为 ld64.lld / ld / ld64 的入口。
set -e

REAL=$(ls -1 /usr/lib/llvm-*/bin/ld64.lld 2>/dev/null | head -1)
if [ -z "$REAL" ]; then
  REAL=$(command -v ld64.lld-18 2>/dev/null || command -v ld64.lld 2>/dev/null || true)
fi
if [ -z "$REAL" ] || [ "$REAL" = "$0" ]; then
  echo "ld64 wrapper: cannot locate real ld64.lld" >&2
  exit 1
fi

args=("$@")
newargs=()
arch=""
out=""
i=0
n=${#args[@]}
while [ $i -lt $n ]; do
  a="${args[$i]}"
  case "$a" in
    -arch)
      arch="${args[$((i+1))]}"; i=$((i+2)); continue;;
    -iphoneos_version_min|-miphoneos-version-min)
      i=$((i+2)); continue;;
    -o)
      out="${args[$((i+1))]}"; newargs+=("$a" "$out"); i=$((i+2)); continue;;
  esac
  newargs+=("$a"); i=$((i+1))
done

if [ -z "$arch" ]; then
  case "$out" in
    *arm64e*) arch=arm64e;;
    *arm64*)  arch=arm64;;
    *)        arch=arm64;;
  esac
fi

has_sys=0
for a in "${newargs[@]}"; do case "$a" in *libSystem*) has_sys=1;; esac; done
[ $has_sys -eq 0 ] && newargs+=(-lSystem)

newargs+=(-arch "$arch")
newargs+=(-platform_version ios 15.0 15.0)

exec "$REAL" "${newargs[@]}"
