// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "MediaBridgeMac",
    platforms: [.macOS(.v13)],
    products: [
        .library(name: "MediaBridgeMac", targets: ["MediaBridgeMac"]),
    ],
    targets: [
        .target(name: "MediaBridgeMac"),
        .testTarget(name: "MediaBridgeMacTests", dependencies: ["MediaBridgeMac"]),
    ],
    swiftLanguageModes: [.v6]
)
