#!/bin/zsh
# Rebuilds Qrono, then quits the running copy and opens the new one. A failed build leaves both alone.
set -euo pipefail
"$(dirname "$0")/make-app.sh"
cd "$(dirname "$0")/.."
if pkill -x Qrono; then
  while pgrep -x Qrono >/dev/null; do sleep 0.1; done
fi
open Qrono.app
