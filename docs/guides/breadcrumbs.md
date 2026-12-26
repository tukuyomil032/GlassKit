# GlassBreadcrumbBar

The path to where people are, one button per step. New steps push in from the right, and steps that leave shrink back into their parent.

[API reference](../api/breadcrumbs.md#glassbreadcrumbbar) · [日本語](../ja/guides/breadcrumbs.md)

## Follow a path

![Two folders push in from the right; clicking Projects draws them back](../images/crumbs-basic.webp)

<!-- snippet: crumbs-basic -->
```swift
struct FolderPath: View {
    @State private var path = ["Home", "Projects"]

    var body: some View {
        VStack(spacing: 18) {
            GlassBreadcrumbBar(
                path: path,
                open: { depth in path = Array(path.prefix(depth + 1)) },
                drop: { _, _ in false },
                label: { depth, title in
                    Label(title, systemImage: depth == 0 ? "house.fill" : "folder.fill")
                }
            )
            .frame(height: 30)
            Button("Open Website/Images") { path = ["Home", "Projects", "Website", "Images"] }
                .glassButtonStyle()
        }
    }
}
```

- `path` goes from the top to the current place. Change it and the bar animates the difference.
- `open` gets the `depth` of the clicked step: 0 is the first.
- `label` draws one step. Use the depth to give the first one its own icon.
- When the path is too long, the steps before the current one are shortened first.

## Drop onto a step

![A file is dragged onto Projects, which swells, and the text below says where it went](../images/crumbs-drop.webp)

<!-- snippet: crumbs-drop -->
```swift
struct DropPath: View {
    let path = ["Home", "Projects", "Website"]
    @State private var note = "Drag the file onto a folder"

    var body: some View {
        VStack(spacing: 18) {
            Label("Notes.txt", systemImage: "doc.fill").draggable("Notes.txt")
            GlassBreadcrumbBar(
                path: path,
                open: { _ in },
                drop: { depth, items in
                    note = "Moved \(items.joined(separator: ", ")) to \(path[depth])"
                    return true
                },
                label: { _, title in Text(title) })
            Text(note).font(.caption).foregroundStyle(.secondary)
        }
    }
}
```

`drop` gets the depth and the dropped strings. Return `false` to refuse. The current folder never takes a drop, because what is being dragged is already in it.

## Without glass

![Home, Projects and Website as plain text](../images/crumbs-plain.webp)

<!-- snippet: crumbs-plain -->
```swift
GlassBreadcrumbBar(
    path: path, look: .plain, open: { _ in }, drop: { _, _ in false },
    label: { _, title in Text(title) })
```

`look: .plain` draws text only, for a bar that already sits on glass or at the bottom of a window. The motion stays the same.

## Good and bad

### Pass the whole path

Each step is known by the full path down to it, not by its name. `["Home", "Images"]` and `["Home", "Website", "Images"]` end in different steps. If you pass only the last few folders, the bar treats the same folder as a new one every time the start of the path changes.
