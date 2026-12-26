# Look and motion settings

Settings that go through the environment. Set them once near the top of a window and they reach every GlassKit view inside.

[API reference](../api/appearance.md) · [日本語](../ja/guides/appearance.md)

| Environment value | Default | What it changes |
| --- | --- | --- |
| [`glassAppearance`](#see-the-macos-15-look) | Follows the system | macOS 15 look, speed, Reduce Motion |
| [`glassMeltStyle`](liquid-bar.md#two-ways-to-draw) | `.custom` | Who draws the glass of bars and torn-off pieces |
| [`glassPressStyle`](#how-a-press-feels) | `.spring` | What glass does while held |
| [`glassHaptics`](#haptics) | `false` | Taps on the trackpad |
| [`glassSegmentedPickerStyle`](choosing.md#the-systems-control) | `.glassKit` | How segmented pickers draw |

## See the macOS 15 look

![On the left Liquid Glass, on the right the material used on macOS 15](../images/look-fallback.webp)

<!-- snippet: look-fallback -->
```swift
struct FallbackPreview: View {
    var body: some View {
        HStack(spacing: 40) {
            sample
            sample.environment(\.glassAppearance, GlassAppearance(forcesFallback: true))
        }
    }

    private var sample: some View {
        VStack(spacing: 12) {
            GlassSegmentedPicker(["Day", "Week"], selection: .constant("Day"), title: { $0 })
            Button("Save") {}.glassButtonStyle(prominent: true)
        }
    }
}
```

`forcesFallback` draws on macOS 26 what people on macOS 15 see. Check every screen this way: it needs no second Mac.

## Slow down

![A group splits and melts back at a quarter of the speed](../images/look-slow.webp)

<!-- snippet: look-slow -->
```swift
struct SlowBar: View {
    var body: some View {
        EditBar()
            .environment(\.glassAppearance, GlassAppearance(slowdown: 4))
    }
}
```

`slowdown: 4` plays GlassKit's springs at a quarter speed, which helps when you check a change of shape. `reducesMotion: true` turns the motion off whatever the system says. Leave both alone in a released app.

## How a press feels

![The left button swells and stretches when pulled, the right one hardly moves](../images/look-press.webp)

<!-- snippet: look-press -->
```swift
struct PressStyles: View {
    var body: some View {
        HStack(spacing: 30) {
            Button("Spring") {}.glassButtonStyle()
            Button("System") {}.glassButtonStyle()
                .environment(\.glassPressStyle, .system)
        }
        .controlSize(.large)
    }
}
```

`.spring` is GlassKit's motion: swell, glow, stretch. `.system` leaves it to macOS, which moves glass very little under a pointer. Choose `.system` if your app should feel like the system's own buttons.

## Haptics

<!-- snippet: look-haptics -->
```swift
struct SettingsAwareBar<Content: View>: View {
    @AppStorage("haptics") private var haptics = false
    @ViewBuilder let content: Content

    var body: some View {
        content.environment(\.glassHaptics, haptics)
    }
}
```

Off by default. When on, people with a Force Touch trackpad feel a tap when a piece tears off, when a dragged button catches on a group, and when a folder dents. Taps closer than 0.15 seconds become one. Give people a setting for it.

## Your own parts

<!-- snippet: look-own -->
```swift
struct Badge: View {
    let text: String
    @Environment(\.glassAppearance) private var appearance

    var body: some View {
        Text(text)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .glassSurface(Capsule())
            // The material needs a clearer edge than real glass does.
            .overlay { if !appearance.usesLiquidGlass { Capsule().strokeBorder(.secondary) } }
    }
}
```

`glassSurface` already follows the settings. Read `glassAppearance` when your view needs something more on macOS 15. `usesLiquidGlass` is false on macOS 15 and when the fallback is forced, so it is right in both cases, while `#available(macOS 26, *)` misses the second.

For the same sizes as GlassKit's bars, use the numbers in [`GlassTuning`](../api/appearance.md#glasstuning), such as `toolbarHeight` and `groupGap`. They are constants; you cannot change them.

## Good and bad

### Set the environment above, not beside

An environment value reaches the views inside the one it is set on. `Bar().environment(\.glassHaptics, true)` changes that bar only. Popovers and sheets take the environment of the view that opens them, but a separate window does not: set it again there.
