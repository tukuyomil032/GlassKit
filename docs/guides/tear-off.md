# Tearing off and denting

Two small motions that show where something came from and where it would go.

[`GlassTearOff`](../api/motion.md#glasstearoff) · [`glassDropDent`](../api/motion.md#glassdropdentistargeted) · [日本語](../ja/guides/tear-off.md)

## A button that tears off a field

![A round button pulls out of the end of a message field, floats above it, and melts back when clicked](../images/tear-basic.webp)

<!-- snippet: tear-basic -->
```swift
struct MessageField: View {
    @State private var message = ""
    @State private var isAwayFromEnd = false

    var body: some View {
        VStack(spacing: 20) {
            GlassTearOff(isTorn: isAwayFromEnd) {
                TextField("Message", text: $message)
                    .textFieldStyle(.plain)
                    .padding(.horizontal, 16)
                    .frame(width: 280, height: 40)
            } piece: {
                Button {
                    isAwayFromEnd = false
                } label: {
                    Image(systemName: "arrow.down").frame(maxWidth: .infinity, maxHeight: .infinity)
                        .contentShape(Circle())
                }
                .buttonStyle(.plain)
                .help("Jump to latest")
            }
            Button("Scroll up") { isAwayFromEnd = true }
                .glassButtonStyle()
        }
    }
}
```

- While `isTorn` is true, the piece floats above the right end of the field. Use it for something that belongs to the field but is not always needed, such as jumping to the latest message.
- Leave out the glass in both closures. `GlassTearOff` draws it.
- `isSwollen: true` makes the field a few points bigger. Tie it to the field's focus.
- `pieceSize` is the width and height of the piece, 36 points unless set.

## A folder that dents

![The folder sinks as a file is held over it, and springs back when the file is dropped](../images/dent-basic.webp)

<!-- snippet: dent-basic -->
```swift
struct FolderTile: View {
    @State private var isTargeted = false
    @State private var count = 3

    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: "folder.fill").font(.system(size: 44)).foregroundStyle(.blue)
            Text("Archive (\(count))").font(.callout)
        }
        .padding(8)
        .glassDropDent(isTargeted: isTargeted)
        .dropDestination(for: String.self) { files, _ in
            count += files.count
            return true
        } isTargeted: {
            isTargeted = $0
        }
    }
}
```

Pass the value from `isTargeted`. The view sinks to 94% while a drag is over it and springs back past its size when the drag leaves or drops. It works on any drop target and draws no glass.

## Good and bad

### Leave room above the field

The torn piece is drawn over whatever is above the field and does not push it away. It needs its own size plus 10 points: 46 points with the default size. In a scroll view or a clipped view, a field at the top edge shows only part of the piece. Add padding above it.
