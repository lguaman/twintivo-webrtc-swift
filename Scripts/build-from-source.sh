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
IOS_OUT="$WEBRTC_SRC_DIR/out_spm_ios"
TVOS_OUT="$WEBRTC_SRC_DIR/out_spm_tvos"

apply_tvos_patches() {
  local mtl_header="$WEBRTC_SRC_DIR/sdk/objc/components/renderer/metal/RTCMTLRenderer.h"
  local camera_src="$WEBRTC_SRC_DIR/sdk/objc/components/capturer/RTCCameraVideoCapturer.m"

  if [[ ! -f "$mtl_header" || ! -f "$camera_src" ]]; then
    echo "Missing expected source files for tvOS patching in $WEBRTC_SRC_DIR." >&2
    exit 1
  fi

  perl -0777 -i -pe 's/#if TARGET_OS_IPHONE\b/#if TARGET_OS_IPHONE || TARGET_OS_TV/g; s/#if TARGET_OS_IOS\b/#if TARGET_OS_IOS || TARGET_OS_TV/g' "$mtl_header"
  perl -0777 -i -pe 's/TARGET_OS_IPHONE/TARGET_OS_IOS/g' "$camera_src"
}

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

apply_tvos_patches

rm -rf "$OUTPUT_DIR/WebRTC.xcframework" "$IOS_OUT" "$TVOS_OUT"

# iOS slices.
"${RUNNER[@]}" \
  --build_config release \
  --arch device:arm64 simulator:arm64 simulator:x64 \
  --output-dir "$IOS_OUT"

# tvOS slices.
# Note: simulator:x64 currently fails due libvpx objects tagged as iOS simulator.
"${RUNNER[@]}" \
  --build_config release \
  --arch device:arm64 simulator:arm64 \
  --output-dir "$TVOS_OUT" \
  --extra-gn-args 'target_platform="tvos" use_blink=true ios_deployment_target="17.0"'

xcodebuild -create-xcframework \
  -framework "$IOS_OUT/device/WebRTC.framework" \
  -framework "$IOS_OUT/simulator/WebRTC.framework" \
  -framework "$TVOS_OUT/device/WebRTC.framework" \
  -framework "$TVOS_OUT/simulator/WebRTC.framework" \
  -output "$OUTPUT_DIR/WebRTC.xcframework"

cp "$TVOS_OUT/WebRTC.xcframework/LICENSE.md" "$OUTPUT_DIR/WebRTC.xcframework/LICENSE.md"

echo "Built: $OUTPUT_DIR/WebRTC.xcframework"
