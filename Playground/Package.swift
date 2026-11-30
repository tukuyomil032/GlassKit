// swift-tools-version: 6.2
// SPDX-License-Identifier: MIT

import PackageDescription

let package = Package(
    name: "GlassKitPlayground",
    platforms: [.macOS(.v26)],
    dependencies: [
        .package(path: "..")
    ],
    targets: [
        .executableTarget(
            name: "GlassKitPlayground",
            dependencies: [
                .product(name: "GlassKit", package: "glasskit")
            ]
        )
    ]
)
