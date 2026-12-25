// swift-tools-version: 6.0
// SPDX-License-Identifier: MIT
//
// A package of its own, so nothing here reaches apps that use GlassKit. It
// builds against the GlassKit in this checkout.

import PackageDescription

let package = Package(
    name: "GlassKitPlayground",
    defaultLocalization: "en",
    platforms: [.macOS(.v15)],
    dependencies: [
        .package(name: "GlassKit", path: "..")
    ],
    targets: [
        .executableTarget(
            name: "GlassKitPlayground",
            dependencies: ["GlassKit"],
            resources: [.process("Resources")],
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
        .testTarget(
            name: "GlassKitPlaygroundTests",
            dependencies: ["GlassKitPlayground"],
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
    ]
)
