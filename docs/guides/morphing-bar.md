# MorphingBar

A row of icon buttons in groups of glass. Groups grow out of their neighbors when they appear and melt back when they leave.

It needs only a name and a symbol per button. For menus, a search field in the bar, or customizing, use [`GlassLiquidBar`](liquid-bar.md).

[API reference](../api/bars.md#morphingbar) · [日本語](../ja/guides/morphing-bar.md)

## Groups that come and go

![Selecting adds a second group with Copy and Delete; clicking again melts it away](../images/morphing-basic.webp)

<!-- snippet: morphing-basic -->
```swift
struct SelectionBar: View {
    @State private var hasSelection = false

    var body: some View {
        MorphingBar(groups: [
            GlassBarGroup(
                id: "main",
                items: [
                    GlassBarItem(id: "new", title: "New", symbol: "plus"),
                    GlassBarItem(id: "select", title: "Select", symbol: "checkmark.circle") { hasSelection.toggle() },
                ]),
            GlassBarGroup(
                id: "selection",
                items: hasSelection
                    ? [
                        GlassBarItem(id: "copy", title: "Copy", symbol: "doc.on.doc"),
                        GlassBarItem(id: "delete", title: "Delete", symbol: "trash"),
                    ] : []),
        ])
    }
}
```

- A group without items is left out, so you can keep every group in the list and empty the ones that do not apply.
- `title` is the tooltip and what VoiceOver reads. It is not drawn.
- `isEnabled: false` dims a button and stops its clicks.

## Open a popover

![Info opens a popover under its button](../images/morphing-popover.webp)

<!-- snippet: morphing-popover -->
```swift
struct InfoBar: View {
    @State private var showsInfo = false

    var body: some View {
        MorphingBar(groups: [
            GlassBarGroup(
                id: "main",
                items: [
                    GlassBarItem(id: "undo", title: "Undo", symbol: "arrow.uturn.backward", isEnabled: false),
                    GlassBarItem(
                        id: "info", title: "Info", symbol: "info.circle",
                        popover: GlassBarPopover(isPresented: $showsInfo) {
                            Text("Last saved at 10:24").padding()
                        }),
                ])
        ])
    }
}
```

A button with a `popover` opens it, and its `action` does not run. You own the binding, so your code can close the popover too.

## Which bar to use

| | `MorphingBar` | `GlassLiquidBar` |
| --- | --- | --- |
| A button is | A title and an SF Symbol | Any view |
| Menus | No | Yes |
| Buttons as wide as you like, such as a search field | No | Yes |
| Customizing | No | Yes |
| Melting on macOS 15 | No, groups fade and grow | Yes |
| You list every possible id | No | Yes, in `universe` |

## Good and bad

### Keep group ids the same

Name groups by what they are for, such as `"selection"`. The glass follows the id: with a new id on every update, a group vanishes and another appears instead of changing shape.
