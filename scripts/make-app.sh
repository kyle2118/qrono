#!/bin/zsh
# Builds Qrono (release) and puts Qrono.app in the repo root.
set -euo pipefail
source "$(dirname "$0")/env.sh"
xcode -configuration Release build
rm -rf Qrono.app
ditto .build/xcode/Build/Products/Release/Qrono.app Qrono.app
echo "Built $PWD/Qrono.app"
