# GlassLiquidBar

A toolbar made of glass. Buttons in a group share one piece of glass, and the glass flows into its new shape when buttons or groups change.

Use it for a toolbar whose buttons change with the screen, that opens into a search field, or that people customize. For plain icon buttons, [`MorphingBar`](../api/bars.md#morphingbar) takes less code.

[API reference](../api/bars.md#glassliquidbar) · [日本語](../ja/guides/liquid-bar.md)

> The pictures on this page use Apple's glass on macOS 26. Set it once, near the top of your window: `.environment(\.glassMeltStyle, .system)`. See [Two ways to draw](#two-ways-to-draw).

## Buttons and groups

![Clicking List and Grid moves the highlight; pulling the back and forward buttons stretches their glass](../images/liquid-bar-basic.webp)

<!-- snippet: liquid-bar-basic -->
```swift
struct ViewSwitcher: View {
    @State private var selected = "grid"

    var body: some View {
        GlassLiquidBar(
            groups: [
                [icon("back", "chevron.left", "Back"), icon("forward", "chevron.right", "Forward")],
                [mode("grid", "square.grid.2x2", "Grid"), mode("list", "list.bullet", "List")],
            ],
            universe: ["back", "forward", "grid", "list"])
    }

    private func icon(_ id: String, _ symbol: String, _ help: String) -> GlassBarSlot {
        GlassBarSlot(
            id: id, help: help, action: { print(id) },
            label: { Image(systemName: symbol) })
    }

    private func mode(_ id: String, _ symbol: String, _ help: String) -> GlassBarSlot {
        GlassBarSlot(
            id: id, help: help, action: { selected = id },
            label: { Image(systemName: symbol).foregroundStyle(selected == id ? Color.accentColor : .primary) })
    }
}
```

- `groups` is an array of arrays: each inner array is one piece of glass.
- `help` is the tooltip and the name VoiceOver reads. Write what the button does.
- A button is 36 points wide unless you pass `width`. The bar is 34 points high unless you pass `height`.
- Pressing, pulling and letting go are animated for you.
- The bar has no selected state. Show one in the label, as `mode` does.
- `isEnabled: false` dims a button and stops its clicks.

## Open a search field

![The search button turns into a field, text is typed, and the bar closes again](../images/liquid-bar-search.webp)

<!-- snippet: liquid-bar-search -->
```swift
struct SearchBar: View {
    @State private var isSearching = false
    @State private var query = ""
    @FocusState private var isFocused: Bool

    var body: some View {
        GlassLiquidBar(
            groups: isSearching ? [[close], [field]] : [[grid, list], [search]],
            // Every button either look can show, in the order they sit in the bar.
            universe: ["close", "grid", "list", "field", "search"])
    }

    private var search: GlassBarSlot {
        GlassBarSlot(
            id: "search", help: "Search", action: { isSearching = true },
            label: { Image(systemName: "magnifyingglass") })
    }

    private var field: GlassBarSlot {
        GlassBarSlot(id: "field", width: 220, help: "Search field") {
            TextField("Search", text: $query)
                .textFieldStyle(.plain)
                .focused($isFocused)
                .padding(.horizontal, 14)
                .onAppear { isFocused = true }
        }
    }

    private var close: GlassBarSlot {
        GlassBarSlot(
            id: "close", help: "Close search", action: { (isSearching, query) = (false, "") },
            label: { Image(systemName: "chevron.left") })
    }

    private var grid: GlassBarSlot { GlassBarSlot(id: "grid", help: "Grid") { Image(systemName: "square.grid.2x2") } }
    private var list: GlassBarSlot { GlassBarSlot(id: "list", help: "List") { Image(systemName: "list.bullet") } }
}
```

Give the bar other groups and it animates the change, so no `withAnimation` is needed. A field is a button with a wide label: put any view in it.

`universe` lists every id the bar can ever show, in order. A button that leaves then flows into the one before it.

## Menus and popovers

![A menu opens from the plus button and an item is chosen; the info button opens a popover](../images/liquid-bar-menu.webp)

<!-- snippet: liquid-bar-menu -->
```swift
struct NewItemBar: View {
    @State private var last = "Nothing yet"
    @State private var showsInfo = false

    var body: some View {
        VStack(spacing: 14) {
            Text(last).foregroundStyle(.secondary)
            GlassLiquidBar(groups: [[new, info]], universe: ["new", "info"])
        }
    }

    private var new: GlassBarSlot {
        GlassBarSlot(
            id: "new", help: "New",
            menu: {
                Button("New File") { last = "New File" }
                Button("New Folder") { last = "New Folder" }
            },
            label: { Image(systemName: "plus") })
    }

    private var info: GlassBarSlot {
        GlassBarSlot(
            id: "info", help: "Info",
            popover: GlassBarPopover(isPresented: $showsInfo) {
                Text("12 items, 48 MB").padding()
            },
            label: { Image(systemName: "info.circle") })
    }
}
```

A button does one of three things: run `action`, open `menu`, or open `popover`. Each has its own initializer.

> On macOS 15 and with the `.custom` look, menus and popovers need GlassKit 0.2.2 or later.

## Split and join groups

![The trash button splits off into its own piece of glass and joins the group again](../images/liquid-bar-regroup.webp)

<!-- snippet: liquid-bar-regroup -->
```swift
struct EditBar: View {
    @State private var isSplit = false

    var body: some View {
        GlassLiquidBar(
            groups: isSplit ? [[rename, copy], [trash]] : [[rename, copy, trash]],
            universe: ["rename", "copy", "trash"])
    }

    private var rename: GlassBarSlot {
        GlassBarSlot(id: "rename", help: "Rename") { Image(systemName: "pencil") }
    }
    private var copy: GlassBarSlot {
        GlassBarSlot(id: "copy", help: "Duplicate") { Image(systemName: "plus.square.on.square") }
    }
    private var trash: GlassBarSlot {
        GlassBarSlot(
            id: "trash", help: "Move to Trash", action: { isSplit.toggle() },
            label: { Image(systemName: "trash") })
    }
}
```

Move a button to another group and keep its id. The glass tears apart, and melts together again when the button comes back.

## Two ways to draw

![The same bar twice: the custom look is darker and pulls necks between the pieces, the system look is Apple's bright glass](../images/liquid-bar-melt-styles.webp)

| `glassMeltStyle` | macOS 26 | macOS 15 | A pull stretches |
| --- | --- | --- | --- |
| `.custom` (default) | GlassKit's own shape, with a neck between pieces that part | The same shape in a material | The button |
| `.system` | Apple's Liquid Glass | Same as `.custom` | The whole group |

Choose `.system` for a bar that sits next to other Liquid Glass. Choose `.custom` when the bar has to move the same way on macOS 15 and 26.

## Good and bad

### List every id in `universe`

With the `.custom` look, and always on macOS 15, a button missing from `universe` gets no glass.

| Good | Bad |
| --- | --- |
| ![Both buttons sit on glass](../images/liquid-bar-universe-good.webp) | ![The search button has no glass behind it](../images/liquid-bar-universe-bad.webp) |

Good:

<!-- snippet: liquid-bar-universe-good -->
```swift
GlassLiquidBar(groups: [[back], [search]], universe: ["back", "search"])
    .environment(\.glassMeltStyle, .custom)
```

Bad:

<!-- snippet: liquid-bar-universe-bad -->
```swift
GlassLiquidBar(groups: [[back], [search]], universe: ["back"])
    .environment(\.glassMeltStyle, .custom)
```

`.system` on macOS 26 hides this mistake, so also look at the bar with `.environment(\.glassAppearance, GlassAppearance(forcesFallback: true))`, the macOS 15 look.

### Keep ids the same

The bar follows a button by its `id`. An id made from a counter, an array index or `UUID()` is a different button after every update: it fades out and in instead of moving, and a press is cut short. Use a fixed name such as `"search"`.
