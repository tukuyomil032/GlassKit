# GlassKit Playground

GlassKit Playground is a native macOS app for exploring the package's SwiftUI components in complete app screens. It opens on a plugin library mockup, with file browser and document editor mockups alongside individual component previews.

## Requirements

- macOS 26 or later
- Swift 6.2 or later
- Xcode 26 or later

## Build and run

From the repository root, run:

```sh
./build.sh
./run.sh
```

The app bundle is created at `.build/GlassKit Playground.app`. `run.sh` builds the package and opens that bundle.

## Controls

Rendering, appearance, Reduce Motion, animation speed, and Inspector visibility live in the window's upper-right toolbar. The Inspector changes the selected mockup or component immediately. For example, the plugin library preview combines search, segmented navigation, category and sort menus, glass surfaces, and install buttons. The file browser and document editor mockups use GlassKit bars, fields, pickers, buttons, and surfaces in context.

These controls update GlassKit's actual environment values and sample bindings. GlassKit's material fallback does not expose independent substrate, sheen, or specular values, so the Inspector does not show controls for them.

## Add a custom sample

Edit `Sources/GlassKitPlayground/Samples/CustomSample.swift` and build again with `./run.sh`. The Playground does not evaluate arbitrary source or include an in-app code editor; your sample is compiled as normal Swift code against the local GlassKit package.

To add another navigation page, add its case to `PlaygroundPage` in `PlaygroundState.swift`, route it from `PreviewCanvas.swift`, and add any matching controls to `InspectorPanel.swift`.
