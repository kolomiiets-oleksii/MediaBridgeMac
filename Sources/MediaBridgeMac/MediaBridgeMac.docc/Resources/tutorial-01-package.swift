// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "TopSongs",
    platforms: [.macOS(.v13)],
    dependencies: [
        .package(url: "https://github.com/kolomiiets-oleksii/MediaBridgeMac.git", from: "0.1.0")
    ],
    targets: [
        .executableTarget(
            name: "TopSongs",
            dependencies: [.product(name: "MediaBridgeMac", package: "MediaBridgeMac")])
    ]
)
