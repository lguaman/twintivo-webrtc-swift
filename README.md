# WebRTCSwiftPackage

Swift Package that exposes WebRTC as a binary target for iOS and tvOS.

The bundled tvOS simulator slice is arm64 (Apple Silicon).

## Package Product

- `WebRTCKit`
  - Re-exports `WebRTC` from `Artifacts/WebRTC.xcframework`.

## Add to Xcode (Local)

1. `File` -> `Add Package Dependencies...`
2. `Add Local...`
3. Select this folder.

## Add to `Package.swift` (Git)

```swift
.package(url: "https://github.com/<your-org>/WebRTCSwiftPackage.git", from: "1.0.0")
```

Then depend on product `WebRTCKit`.

## Rebuild Binary from Source

The included binary was built from WebRTC source checkout commit:
`7d6c068013049f656b836fe46fdd8bba940d23ce`.

To rebuild legally/auditably:

```bash
WEBRTC_SRC_DIR=/path/to/webrtc/src ./Scripts/build-from-source.sh
```

`WEBRTC_SRC_DIR` must point to a synced WebRTC source checkout that contains `tools_webrtc/ios/build_ios_libs.py`.

## Legal

- `LICENSE`: WebRTC license
- `THIRD_PARTY_LICENSES.md`: third-party license texts bundled by WebRTC build tooling
- `NOTICE.md`: source/provenance notice
