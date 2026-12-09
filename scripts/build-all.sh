#!/usr/bin/env bash
# Validate and compile every device in devices/.
# Usage: ./scripts/build-all.sh          (compile all)
#        ./scripts/build-all.sh --check  (validate config only, fast)
set -euo pipefail
cd "$(dirname "$0")/.."

cmd="compile"
[[ "${1:-}" == "--check" ]] && cmd="config"

for f in devices/*.yaml; do
  [[ "$(basename "$f")" == "secrets.yaml" ]] && continue
  echo "=== $cmd: $f ==="
  if [[ "$cmd" == "config" ]]; then
    esphome config "$f" > /dev/null
  else
    esphome compile "$f"
  fi
  echo "OK"
done
echo "All devices passed."
