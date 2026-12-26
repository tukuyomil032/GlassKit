# Choosing one of several

Three controls for picking one value.

| Control | Use it when |
| --- | --- |
| [`GlassSegmentedPicker`](#segments) | There are two to five short options, always in view |
| [`GlassChoiceButton`](#a-button-with-a-list) | There are more options, or little room |
| [`GlassChoiceList`](#your-own-popover) | The popover needs something besides the options |

[API reference](../api/controls.md) · [日本語](../ja/guides/choosing.md)

## Segments

![The glass slides to the clicked segment, and follows the pointer when it is dragged along the strip](../images/choose-segments.webp)

<!-- snippet: choose-segments -->
```swift
struct RangePicker: View {
    @State private var range = "Week"

    var body: some View {
        GlassSegmentedPicker(["Day", "Week", "Month"], selection: $range, title: { $0 })
    }
}
```

Options can be any `Hashable` value; `title` turns one into text. A click moves the glass, and so does dragging along the strip.

### Symbols only

![A picker with a grid, a list and a columns symbol](../images/choose-symbols.webp)

<!-- snippet: choose-symbols -->
```swift
enum Layout: String, CaseIterable {
    case grid, list, columns

    var symbol: String {
        switch self {
        case .grid: "square.grid.2x2"
        case .list: "list.bullet"
        case .columns: "rectangle.split.3x1"
        }
    }
}

struct LayoutPicker: View {
    @State private var layout = Layout.grid

    var body: some View {
        GlassSegmentedPicker(
            Layout.allCases, selection: $layout, title: { $0.rawValue.capitalized }, symbol: { $0.symbol },
            showsTitles: false)
    }
}
```

With `showsTitles: false`, the title becomes the tooltip and the VoiceOver label. Without a `symbol`, titles always show.

### The system's control

In a window's toolbar you may want Apple's own segmented control. Pass `style: .system`, or set it for a whole view with `.environment(\.glassSegmentedPickerStyle, .system)`. In the content of a window the system draws this control with an accent-colored fill, not glass, so keep the default there. On macOS 15 `.system` draws the default.

## A button with a list

![The button opens a list with two headings; Modified is chosen and the button shows it](../images/choose-button.webp)

<!-- snippet: choose-button -->
```swift
struct SortButton: View {
    @State private var sort = "Name"

    var body: some View {
        GlassChoiceButton(
            symbol: "arrow.up.arrow.down", selection: $sort, options: ["Name", "Kind", "Created", "Modified"],
            title: { $0 },
            section: { ["Created", "Modified"].contains($0) ? "Date" : "File" })
    }
}
```

- The button shows the current value. The list checks it.
- People can also move with the arrow keys, choose with Return and close with Escape.
- `section` gives the heading for an option. Leave it out for a plain list.

## Your own popover

![A popover with three themes and a link under them](../images/choose-list.webp)

<!-- snippet: choose-list -->
```swift
struct ThemeButton: View {
    @State private var theme = "Automatic"
    @State private var isOpen = false

    var body: some View {
        Button("Theme: \(theme)") { isOpen = true }
            .glassButtonStyle()
            .popover(isPresented: $isOpen, arrowEdge: .bottom) {
                VStack(spacing: 0) {
                    GlassChoiceList(options: ["Automatic", "Light", "Dark"], selection: theme, title: { $0 }) {
                        theme = $0
                        isOpen = false
                    }
                    Divider()
                    Button("More Themes…") { isOpen = false }
                        .buttonStyle(.link)
                        .padding(8)
                }
            }
    }
}
```

`GlassChoiceList` is the list alone. It does not change your value or close the popover; do both in the closure.

## Good and bad

### Sort options by section first

A heading appears where the section changes from the option before. With the options `Name`, `Created`, `Kind`, the heading "File" appears twice. List the options of one section together.

### Give every option its own value

Options are told apart by their value. Two equal values share one place, and the glass cannot tell which segment is chosen. Use an enum or an id, and make the text in `title`.
