#!/usr/bin/env bash
# Build and upload one device, then show its logs (Ctrl+C to stop).
# Usage: ./scripts/flash.sh living-room-sensor            (OTA by device name)
#        ./scripts/flash.sh living-room-sensor /dev/ttyUSB0  (USB cable)
#        Add --no-logs at the end to stop after flashing.
set -euo pipefail
cd "$(dirname "$0")/.."

options=()
args=()
for arg in "$@"; do
  case "$arg" in
    --no-logs) options+=(--no-logs) ;;
    *) args+=("$arg") ;;
  esac
done
set -- ${args[@]+"${args[@]}"}

name="${1:?Usage: $0 <device-name> [port] [--no-logs]}"
file="devices/${name}.yaml"
[[ -f "$file" ]] || { echo "Not found: $file"; exit 1; }

if [[ -n "${2:-}" ]]; then
  esphome run "$file" --device "$2" ${options[@]+"${options[@]}"}
else
  esphome run "$file" --device OTA ${options[@]+"${options[@]}"}
fi
