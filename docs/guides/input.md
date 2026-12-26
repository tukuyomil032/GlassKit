# Text input

A search field and a text field on glass. Both show a ring in the accent color while they have the focus, and swell a little when clicked.

[API reference](../api/controls.md) · [日本語](../ja/guides/input.md)

## Search

![Typing "berry" leaves only Blueberry; the clear button brings the whole list back](../images/input-search.webp)

<!-- snippet: input-search -->
```swift
struct FruitSearch: View {
    @State private var query = ""
    private let fruits = ["Apple", "Banana", "Blueberry", "Cherry"]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            GlassSearchField(text: $query, prompt: "Search fruit", clearLabel: "Clear")
            ForEach(matches, id: \.self) { Text($0).padding(.leading, 12) }
        }
        .frame(width: 240, height: 150, alignment: .top)
        .animation(Motion.snappy, value: matches)
    }

    private var matches: [String] {
        query.isEmpty ? fruits : fruits.filter { $0.localizedCaseInsensitiveContains(query) }
    }
}
```

- `text` changes with every key, so the list can follow as people type.
- The clear button shows only while there is text. `clearLabel` is its name for VoiceOver.
- `onSubmit` runs on Return. Use it for a search that is slow or goes over the network.

## Text

![A name is typed, and Return saves it](../images/input-text.webp)

<!-- snippet: input-text -->
```swift
struct NameField: View {
    @State private var name = ""
    @State private var saved: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            GlassTextField("Name", text: $name) { saved = name }
            Text(saved.map { "Saved as \($0)" } ?? "Press Return to save")
                .font(.caption)
                .foregroundStyle(.secondary)
                .padding(.leading, 12)
        }
        .frame(width: 240)
    }
}
```

The first argument is the placeholder. It is also the field's name for VoiceOver, so keep it short and clear.

## A search field inside a bar

To open a search field out of a toolbar button, make it a wide slot of a `GlassLiquidBar`. See [Open into a search field](liquid-bar.md#open-a-search-field).

## Good and bad

### Set a width

Both fields take all the width they are given. In a wide window that makes a very long capsule. Add `.frame(width: 240)` or `.frame(maxWidth: 320)`.

### Do not add another surface

The fields draw their own glass. `GlassSearchField(…).glassSurface(Capsule())` puts glass on glass, and the outer piece does not swell with the field.
