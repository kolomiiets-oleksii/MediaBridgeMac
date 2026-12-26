// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "MediaBridgeMacExample",
    platforms: [.macOS(.v13)],
    dependencies: [.package(path: "..")],
    targets: [
        .executableTarget(
            name: "mbmac-app", dependencies: [.product(name: "MediaBridgeMac", package: "MediaBridgeMac")]),
        .executableTarget(
            name: "mbmac-demo",
            dependencies: [.product(name: "MediaBridgeMac", package: "MediaBridgeMac")]
        ),
    ],
    swiftLanguageModes: [.v6]
)
