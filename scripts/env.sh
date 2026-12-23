# Shared by the other scripts: finds Xcode even when the Command Line Tools are selected.
cd "$(dirname "$0")/.."
if ! xcodebuild -version >/dev/null 2>&1; then
  export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
  xcodebuild -version >/dev/null || { echo "error: install Xcode 16 or later" >&2; exit 1; }
fi
mkdir -p .build

# Runs xcodebuild with the full log in .build/xcode.log, showing only warnings, errors and failed tests.
xcode() {
  local code=0
  xcodebuild -project Qrono.xcodeproj -scheme Qrono -derivedDataPath .build/xcode \
    -destination "platform=macOS,arch=arm64" "$@" >.build/xcode.log 2>&1 || code=$?
  grep -E '^/.*(error|warning): |^(error|warning): |✘|recorded an issue' .build/xcode.log | sort -u || true
  (( code == 0 )) || echo "xcodebuild failed; full log: .build/xcode.log" >&2
  return $code
}
