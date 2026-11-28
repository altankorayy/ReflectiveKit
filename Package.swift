// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "ReflectiveKit",
    platforms: [
        .iOS(.v17),
        .macOS(.v14)
    ],
    products: [
        .library(name: "ReflectiveKit", targets: ["ReflectiveKit"])
    ],
    targets: [
        .target(name: "ReflectiveKit"),
        .testTarget(name: "ReflectiveKitTests", dependencies: ["ReflectiveKit"])
    ],
    swiftLanguageModes: [.v6]
)
