#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
OUTPUT_DIR="$REPO_DIR/Artifacts"

# Path to a synced WebRTC source checkout (src.git), e.g. /path/to/src
WEBRTC_SRC_DIR="${WEBRTC_SRC_DIR:-}"
if [[ -z "$WEBRTC_SRC_DIR" ]]; then
  echo "Set WEBRTC_SRC_DIR to your WebRTC source checkout path." >&2
  echo "Example: WEBRTC_SRC_DIR=/Volumes/LGExt/dev/WebRTCSwiftPackage ./Scripts/build-from-source.sh" >&2
  exit 1
fi

BUILD_SCRIPT_PY="$WEBRTC_SRC_DIR/tools_webrtc/ios/build_ios_libs.py"
if [[ ! -f "$BUILD_SCRIPT_PY" ]]; then
  echo "Missing build script: $BUILD_SCRIPT_PY" >&2
  exit 1
fi

if command -v vpython3 >/dev/null 2>&1; then
  RUNNER=(vpython3 "$BUILD_SCRIPT_PY")
elif command -v python3 >/dev/null 2>&1; then
  RUNNER=(python3 "$BUILD_SCRIPT_PY")
else
  echo "Missing python3 (or vpython3)." >&2
  exit 1
fi

rm -rf "$OUTPUT_DIR/WebRTC.xcframework"

"${RUNNER[@]}" \
  --build_config release \
  --arch device:arm64 simulator:arm64 simulator:x64 \
  --output-dir "$OUTPUT_DIR"

echo "Built: $OUTPUT_DIR/WebRTC.xcframework"
