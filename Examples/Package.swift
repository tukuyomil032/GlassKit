// swift-tools-version: 6.0
// SPDX-License-Identifier: MIT
//
// The code shown in docs/, and the app that films it. A package of its own, so
// nothing here reaches apps that use GlassKit.

import PackageDescription

let package = Package(
    name: "GlassKitExamples",
    platforms: [.macOS(.v15)],
    dependencies: [
        .package(name: "GlassKit", path: "..")
    ],
    targets: [
        .executableTarget(
            name: "GlassKitExamples",
            dependencies: ["GlassKit"],
            swiftSettings: [.swiftLanguageMode(.v6)]
        )
    ]
)
