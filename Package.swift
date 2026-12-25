// swift-tools-version: 6.0
// SPDX-License-Identifier: MIT

import PackageDescription

let package = Package(
    name: "GlassKit",
    platforms: [.macOS(.v15)],
    products: [
        .library(name: "GlassKit", targets: ["GlassKit"])
    ],
    targets: [
        .target(
            name: "GlassKit",
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
        .testTarget(
            name: "GlassKitTests",
            dependencies: ["GlassKit"],
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
    ]
)
