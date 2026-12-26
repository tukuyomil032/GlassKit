# Letting people customize a bar

Turn a `GlassLiquidBar` into its own editor: people drag buttons to new places, between groups, and on and off the bar.

Your app keeps the layout. The bar tells you where a dragged button would land, and you decide what that means.

[API reference](../api/bars.md#glassbarediting) · [日本語](../ja/guides/customizing.md)

## Move buttons

![After Customize is clicked, the Trash button is dragged from its group into the first group](../images/customize-basic.webp)

<!-- snippet: customize-basic -->
```swift
struct CustomizableBar: View {
    static let all = ["back", "forward", "share", "tag", "trash"]
    static let symbols = [
        "back": "chevron.left", "forward": "chevron.right", "share": "square.and.arrow.up", "tag": "tag",
        "trash": "trash",
    ]

    @State private var groups = [["back", "forward"], ["share"], ["tag", "trash"]]
    /// The bar as it would be after the drop, while a drag is over it.
    @State private var preview: [[String]]?
    @State private var isEditing = false

    var body: some View {
        VStack(spacing: 16) {
            GlassLiquidBar(groups: (preview ?? groups).map { $0.map(slot) }, universe: Self.all)
                .environment(\.glassBarEditing, isEditing ? editing : nil)
            Button(isEditing ? "Done" : "Customize") { isEditing.toggle() }
                .glassButtonStyle()
        }
    }

    private var editing: GlassBarEditing {
        GlassBarEditing(
            hover: { hover in preview = hover.map { groups.moving($0) } },
            drop: { hover in groups = groups.moving(hover) })
    }

    private func slot(_ id: String) -> GlassBarSlot {
        GlassBarSlot(id: id, help: id.capitalized) { Image(systemName: Self.symbols[id] ?? "questionmark") }
    }
}

extension [[String]] {
    /// The groups after `hover` is dropped: the button joins the target's group.
    func moving(_ hover: GlassBarHover) -> [[String]] {
        var groups = map { $0.filter { $0 != hover.dragged } }
        for index in groups.indices {
            guard let place = groups[index].firstIndex(of: hover.target) else { continue }
            groups[index].insert(hover.dragged, at: hover.placement == .before ? place : place + 1)
        }
        return groups.filter { !$0.isEmpty }
    }
}
```

1. Setting `glassBarEditing` starts customizing. The bar lifts a little, and buttons are dragged instead of pressed. Set it to `nil` to finish.
2. `hover` runs while a drag is over the bar. Show the layout as it would be after the drop, and the buttons make room.
3. `hover` runs with `nil` when the drag leaves. Go back to the saved layout.
4. `drop` runs when the button is let go. Save the layout there.

`GlassBarHover` says which button is `dragged`, which one is the `target`, and the `placement`:

| Placement | Pointer | Meaning |
| --- | --- | --- |
| `.before` | Left 30% of the target | Goes before it, in its group |
| `.onto` | Middle of a button | Joins its group. The group reaches toward the pointer. |
| `.after` | Right 30% of the target | Goes after it, in its group |
| `.alone` | Middle of a space | Becomes a group of its own |

## Add and remove buttons

<!-- snippet: customize-palette -->
```swift
struct BarPalette: View {
    let unused: [String]
    let remove: (String) -> Void

    var body: some View {
        HStack(spacing: 12) {
            ForEach(unused, id: \.self) { id in
                icon(id)
                    .glassBarDraggable(id) { GlassBarDragPreview(title: id.capitalized) { icon(id) } }
            }
        }
        .frame(maxWidth: .infinity, minHeight: 44)
        .contentShape(Rectangle())
        // A button dropped here leaves the bar.
        .dropDestination(for: String.self) { ids, _ in
            GlassBarDrag.shared.end()
            ids.forEach(remove)
            return true
        }
    }

    private func icon(_ id: String) -> some View {
        Image(systemName: CustomizableBar.symbols[id] ?? "questionmark").frame(width: 30, height: 30)
    }
}
```

- `glassBarDraggable` makes any view something to drag into the bar. Its id arrives as `hover.dragged`, the same as for a button that was already there.
- A bar does not remove buttons itself. Give people a place to drop them, such as the palette, and take the id out of your layout.
- Call `GlassBarDrag.shared.end()` in a drop you handle yourself. The button then dissolves as it leaves.
- To put back a whole default layout, call `GlassBarDrag.shared.landed(ids)`. The buttons clear one after another.

## Spaces between groups

<!-- snippet: customize-space -->
```swift
GlassLiquidBar(
    groups: [
        [button("back", "chevron.left")],
        [.spacer(id: "space-1", width: GlassTuning.spaceWidth, help: "Space")],
        [button("search", "magnifyingglass")],
    ],
    universe: ["back", "space-1", "search"])
```

A space is an empty slot. While customizing it shows as a thin line that can be dragged, and it gives people a place to start a new group (`.alone`). List it in `universe` like the buttons, and put it in a group of its own.

## Good and bad

### Save on `drop`, not on `hover`

`hover` runs many times during one drag, and a drag can end outside the bar. Keep the preview in its own state, as above. If `hover` writes to the saved layout, a drag that is let go elsewhere still moves the button.

### Take the button out before putting it in

The dragged button may already be in the bar. Remove `hover.dragged` first, then insert it, as `moving(_:)` does. Otherwise the same id is in the bar twice, and SwiftUI cannot tell which is which.
