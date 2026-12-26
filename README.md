# GlassKit

![Swift 6.0](https://img.shields.io/badge/Swift-6.0-F05138?logo=swift&logoColor=white) ![macOS 15+](https://img.shields.io/badge/macOS-15%2B-000000?logo=apple&logoColor=white) [![License: MIT](https://img.shields.io/badge/License-MIT-blue)](LICENSE)

**Liquid Glass controls and motion for SwiftUI on macOS 15+.**

![A GlassLiquidBar: buttons are pressed and pulled, the bar flows into a search field, and a group splits and melts back](assets/glasskit-loop.webp)

https://github.com/user-attachments/assets/dcf512b9-e1db-4a16-83a3-2637a312816f

[English](README.md) · [日本語](README.ja.md)

GlassKit is a reusable Swift package for building native macOS interfaces with glass surfaces, expressive controls, and fluid motion.

## Components

- Glass surfaces, groups, and buttons
- Customizable `GlassLiquidBar` and `MorphingBar`
- Segmented pickers, choice buttons, search fields, and text fields
- `GlassBreadcrumbBar`, `GlassTearOff`, and drop-target dents
- Rolling number and percent views
- Shared appearance and motion controls

No third-party dependencies.

## Add GlassKit

In Xcode, choose **File → Add Package Dependencies…** and enter `https://github.com/tukuyomil032/GlassKit.git`, or add it to `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/tukuyomil032/GlassKit.git", from: "0.1.0"),
],
targets: [
    .target(
        name: "MyApp",
        dependencies: [.product(name: "GlassKit", package: "GlassKit")]
    ),
]
```

## Quick start

```swift
import GlassKit
import SwiftUI

struct SearchToolbar: View {
    @State private var section = "Servers"
    @State private var query = ""

    var body: some View {
        VStack(spacing: 12) {
            GlassSegmentedPicker(["Servers", "Worlds"], selection: $section, title: { $0 })
            GlassSearchField(text: $query, prompt: "Search", clearLabel: "Clear")
            Button("Add server", systemImage: "plus") {}
                .glassButtonStyle(prominent: true)
        }
        .padding()
    }
}
```

## Documentation

Guides with a picture of every example, the API reference, common mistakes, and rules for AI agents are in [`docs/`](docs/README.md). Start with [Getting started](docs/getting-started.md).

## Requirements

- macOS 15 or later. Liquid Glass needs macOS 26; on macOS 15 the same views use a material look.
- Xcode 26 or later to build, because the sources use the macOS 26 SDK

## Playground

Run `./run.sh` to build and open the macOS Playground. It shows every part on its own, with switches for appearance, Reduce Motion, the macOS 15 look, speed, and language (English and Japanese). It is a separate package in [`Playground/`](Playground) that uses this checkout of GlassKit, so none of it reaches your app.

MIT License. See [LICENSE](LICENSE).
