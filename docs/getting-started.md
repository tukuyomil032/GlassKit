# Getting started

Add GlassKit, build a first screen, and check it on both looks.

[Contents](README.md) · [日本語](ja/getting-started.md)

## What you need

- Xcode 26 or later
- An app for macOS 15 or later

On macOS 26 the views use Liquid Glass. On macOS 15 the same code draws a material, and you do not need `#available`.

## Add the package

In Xcode, choose **File → Add Package Dependencies…** and enter:

```text
https://github.com/tukuyomil032/GlassKit.git
```

Or in `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/tukuyomil032/GlassKit.git", from: "0.2.0")
],
targets: [
    .executableTarget(
        name: "MyApp",
        dependencies: [.product(name: "GlassKit", package: "GlassKit")])
]
```

A package that builds an app also needs `platforms: [.macOS(.v15)]`.

## A first screen

![A picker, a search field, a count and an Add button; adding rolls the count up](images/start-view.webp)

<!-- snippet: start-view -->
```swift
struct ContentView: View {
    @State private var section = "Servers"
    @State private var query = ""
    @State private var count = 3

    var body: some View {
        VStack(spacing: 20) {
            GlassSegmentedPicker(["Servers", "Worlds"], selection: $section, title: { $0 })
            GlassSearchField(text: $query, prompt: "Search \(section.lowercased())", clearLabel: "Clear")
                .frame(width: 260)
            Text("\(count) \(section.lowercased())")
                .font(.title2)
                .rollingNumber(Double(count))
            Button("Add", systemImage: "plus") { count += 1 }
                .glassButtonStyle(prominent: true)
        }
        .padding(40)
        .environment(\.glassMeltStyle, .system)
    }
}
```

What each part does:

1. `GlassSegmentedPicker` changes `section`. The glass slides to the chosen segment.
2. `GlassSearchField` works like a `TextField`.
3. `rollingNumber` rolls the digits when `count` changes.
4. `glassButtonStyle` puts the button on glass. It is still an ordinary `Button`.
5. `glassMeltStyle` set to `.system` makes bars use Apple's glass too. Set it once, near the top.

## Check both looks

Add this line to the outermost view for a moment. It shows on macOS 26 what people on macOS 15 get.

```swift
.environment(\.glassAppearance, GlassAppearance(forcesFallback: true))
```

## Next

- For a toolbar, read [GlassLiquidBar](guides/liquid-bar.md).
- For your own controls, read [Surfaces, groups and buttons](guides/surfaces.md).
- Before you ship, go through [Good and bad](good-and-bad.md).
