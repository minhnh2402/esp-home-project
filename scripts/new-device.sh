#!/usr/bin/env bash
# Create a new device file from a template.
# Usage: ./scripts/new-device.sh bedroom-light "Bedroom Light" esp32
set -euo pipefail
cd "$(dirname "$0")/.."

name="${1:?Usage: $0 <name> <\"Friendly Name\"> [esp32|esp8266]}"
friendly="${2:?Friendly name required}"
board="${3:-esp32}"
file="devices/${name}.yaml"
[[ -e "$file" ]] && { echo "Already exists: $file"; exit 1; }

cat > "$file" <<YAML
substitutions:
  name: ${name}
  friendly_name: ${friendly}
  api_key: !secret ${name//-/_}_api_key

esphome:
  name: \${name}
  friendly_name: \${friendly_name}

packages:
  board: !include ../common/${board}.yaml
  base: !include ../common/base.yaml

# Add your sensors, switches, etc. below
YAML
echo "Created $file"
echo "Now add  ${name//-/_}_api_key: \"\$(openssl rand -base64 32)\""  
echo "to devices/secrets.yaml"
