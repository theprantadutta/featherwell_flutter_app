#!/usr/bin/env bash
# Captures one store screenshot: tool/shot.sh phone|tablet <name>  (e.g. tool/shot.sh phone 01-home)
set -euo pipefail
export MSYS_NO_PATHCONV=1
cd "$(dirname "$0")/.."
case "${1:-}" in
  phone) serial=RR8W901JDRL; dir=screenshots ;;
  tablet) serial=R83X309RLNR; dir=tablet_screenshots ;;
  *) echo "usage: tool/shot.sh phone|tablet <name>" >&2; exit 2 ;;
esac
name="${2:?name, e.g. 01-home}"
adb -s "$serial" exec-out screencap -p > "$dir/$name.png"
echo "saved $dir/$name.png"
