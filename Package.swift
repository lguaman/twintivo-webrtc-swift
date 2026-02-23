// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "WebRTCSwiftPackage",
    platforms: [
        .iOS(.v14),
        .macCatalyst(.v14)
    ],
    products: [
        .library(
            name: "WebRTCKit",
            targets: ["WebRTCKit"]
        )
    ],
    targets: [
        .binaryTarget(
            name: "WebRTC",
            path: "Artifacts/WebRTC.xcframework"
        ),
        .target(
            name: "WebRTCKit",
            dependencies: [
                .target(name: "WebRTC")
            ],
            path: "Sources/WebRTCKit"
        )
    ]
)
