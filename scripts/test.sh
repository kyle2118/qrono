#!/bin/zsh
# Runs the tests. Also renders the main screens to .build/screenshots for visual checks.
# Extra arguments go to xcodebuild, e.g. ./scripts/test.sh -only-testing:QronoTests/PanelLayoutTests
set -euo pipefail
source "$(dirname "$0")/env.sh"
RESULT=.build/test.xcresult
rm -rf "$RESULT"
xcode -configuration Debug -resultBundlePath "$RESULT" test "$@"
xcrun xcresulttool get test-results summary --path "$RESULT" --compact |
  python3 -c 'import json,sys; r=json.load(sys.stdin); print(r["result"], "-", r["passedTests"], "passed,", r["failedTests"], "failed,", r["skippedTests"], "skipped")'
