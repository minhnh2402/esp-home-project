#!/usr/bin/env bash
# Build and upload one device, then show its logs.
# Usage: ./scripts/flash.sh living-room-sensor            (OTA by device name)
#        ./scripts/flash.sh living-room-sensor /dev/ttyUSB0  (USB cable)
set -euo pipefail
cd "$(dirname "$0")/.."

name="${1:?Usage: $0 <device-name> [port]}"
file="devices/${name}.yaml"
[[ -f "$file" ]] || { echo "Not found: $file"; exit 1; }

if [[ -n "${2:-}" ]]; then
  esphome run "$file" --device "$2"
else
  esphome run "$file" --device OTA
fi
