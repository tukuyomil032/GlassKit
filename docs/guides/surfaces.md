# Surfaces, groups and buttons

The glass itself: put any view on a piece of glass, let pieces melt into each other, and give buttons a press that swells and stretches.

Start here when you build a control of your own. For finished controls, see [choosing](choosing.md), [text input](input.md) and [bars](liquid-bar.md).

[API reference](../api/surfaces.md) · [日本語](../ja/guides/surfaces.md)

## Put a view on glass

![A label on a rounded piece of glass, and one on a green capsule](../images/surface-basic.webp)

<!-- snippet: surface-basic -->
```swift
struct NowPlaying: View {
    var body: some View {
        HStack(spacing: 12) {
            Label("Morning Mix", systemImage: "music.note")
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .glassSurface(RoundedRectangle(cornerRadius: 14, style: .continuous))
            Label("Online", systemImage: "checkmark")
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .glassSurface(Capsule(), tint: .green.opacity(0.6))
        }
    }
}
```

- `glassSurface` takes any `Shape`. Add the padding first: the glass is as big as the view it is put on.
- `tint` colors the glass. Lower its opacity to keep it light.
- On macOS 15 the same code draws a material with a thin edge and a shadow.

A surface made this way does not answer the pointer. For something people press, use one of the next two.

## Buttons

![Pulling Cancel stretches it, Export opens a menu, and Save is filled with the accent color](../images/surface-buttons.webp)

<!-- snippet: surface-buttons -->
```swift
struct ReportActions: View {
    @State private var status = "Edited"

    var body: some View {
        VStack(spacing: 14) {
            Text(status).foregroundStyle(.secondary)
            HStack(spacing: 10) {
                Button("Cancel") { status = "Cancelled" }
                Menu("Export") {
                    Button("PDF") { status = "Exported as PDF" }
                    Button("CSV") { status = "Exported as CSV" }
                }
                Button("Save") { status = "Saved" }
                    .glassButtonStyle(prominent: true)
            }
            .glassButtonStyle()
            .controlSize(.large)
        }
    }
}
```

- One `glassButtonStyle()` on a container styles every button and menu inside. A button can still set its own.
- `prominent: true` fills the button with the accent color. Use it for one main action.
- `controlSize` sets the size, as for the system's buttons.
- On macOS 15 these become the system's bordered buttons, without the press motion.

## Your own shape

![The play button swells while held, stretches toward the pointer and springs back](../images/surface-press.webp)

<!-- snippet: surface-press -->
```swift
struct PlayButton: View {
    @State private var isPlaying = false

    var body: some View {
        Button {
            isPlaying.toggle()
        } label: {
            Image(systemName: isPlaying ? "pause.fill" : "play.fill")
                .font(.title2)
                .frame(width: 56, height: 56)
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .glassPressSurface(Circle())
        .help("Play")
    }
}
```

`glassPressSurface` goes around the whole button. It draws the glass and the motion; the button inside still does the work. While held, the glass grows behind the contents, so nothing around it moves.

| Parameter | Use it for |
| --- | --- |
| `stretches: false` | Text fields. They swell, but a drag selects text. |
| `limits` | A piece inside a frame. It sets how far each edge may move out. By default the sides stop 5 points out. |
| `ids` | Playing a press from code with `glassScriptedPress`. |

## A card that tilts

![A card tilts toward the pointer and catches the light, and its edge turns blue when Play is clicked](../images/surface-tilt.webp)

<!-- snippet: surface-tilt -->
```swift
struct AlbumCard: View {
    @State private var isSelected = false

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Morning Mix", systemImage: "music.note").font(.headline)
            Text("24 songs, 1 hour 32 minutes").foregroundStyle(.secondary)
            Button("Play", systemImage: "play.fill") { isSelected = true }
                .glassButtonStyle(prominent: true)
        }
        .padding(18)
        .glassTilt(in: RoundedRectangle(cornerRadius: 16, style: .continuous), isSelected: isSelected)
    }
}
```

- The side under the pointer sinks, up to `degrees` (4 by default), and light falls on the side that comes up.
- `isSelected` draws the edge in the accent color.
- Buttons on the card work while it is tilted.
- The card is drawn, because the system's Liquid Glass stays flat behind a turned view. It looks the same on macOS 15.
- With Reduce Motion the card stays flat and only the light follows the pointer.

## Pieces that melt together

![Two round pieces melt into one, and part again](../images/surface-group.webp)

<!-- snippet: surface-group -->
```swift
struct MeltingPair: View {
    @State private var isApart = false

    var body: some View {
        GlassGroup(spacing: 16) {
            HStack(spacing: isApart ? 40 : 0) {
                piece("star.fill", help: "Favorite")
                piece("heart.fill", help: "Like")
            }
        }
        .animation(Motion.spring, value: isApart)
    }

    private func piece(_ symbol: String, help: String) -> some View {
        Button {
            isApart.toggle()
        } label: {
            Image(systemName: symbol).frame(width: 48, height: 48).contentShape(Circle())
        }
        .buttonStyle(.plain)
        .glassSurface(Circle())
        .help(help)
    }
}
```

- `GlassGroup` melts pieces closer than `spacing` points on macOS 26.
- Animate the distance between them. The melting follows.
- On macOS 15 the pieces move the same way but keep their own edges. For melting on both, use [`GlassLiquidBar`](liquid-bar.md#two-ways-to-draw).

## Good and bad

### Give buttons a surface that answers

Good:

<!-- snippet: surface-press-good -->
```swift
Button("Open", action: open)
    .glassButtonStyle()
```

Bad:

<!-- snippet: surface-press-bad -->
```swift
Button("Open", action: open)
    .buttonStyle(.plain)
    .padding(.horizontal, 12)
    .padding(.vertical, 5)
    .glassSurface(Capsule())
```

The bad one looks like a button and works like one, but its glass does not move when it is pressed. `glassSurface` only draws.

### Keep glass off glass

Do not put a `glassButtonStyle()` button on a view that already has a `glassSurface`. Two layers of glass make the edges unclear. Put the buttons side by side in a `GlassGroup`, or put plain buttons on one surface.
