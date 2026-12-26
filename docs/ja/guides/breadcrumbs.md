# GlassBreadcrumbBar

今いる場所までの道のりを、1段ずつボタンで見せるバーです。深く進むと右から新しい段が入り、戻ると親の段へ縮んで消えます。

[APIリファレンス（英語）](../../api/breadcrumbs.md#glassbreadcrumbbar) · [English](../../guides/breadcrumbs.md)

## パスを表示する

![右から2つのフォルダーが入り、Projectsを押すと戻っていく](../../images/crumbs-basic.webp)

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

- `path`は、一番上から今の場所までの名前です。変えると、違うところだけが動きます。
- `open`には、押した段の`depth`が渡されます。最初の段が0です。
- `label`で1段の見た目を作ります。`depth`を見て、最初の段だけ別のアイコンにできます。
- 長すぎて入らないときは、今の場所より前の段から先に短くなります。

## 段にドロップする

![ファイルをProjectsの上へドラッグするとその段がふくらみ、下の文字に移動先が出る](../../images/crumbs-drop.webp)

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

`drop`には、段の`depth`と、ドロップされた文字列が渡されます。受け取らないときは`false`を返します。今いるフォルダーにはドロップできません。ドラッグ中の項目が、すでにその中にあるからです。

## ガラスを付けない

![Home、Projects、Websiteが文字だけで並ぶ](../../images/crumbs-plain.webp)

<!-- snippet: crumbs-plain -->
```swift
GlassBreadcrumbBar(
    path: path, look: .plain, open: { _ in }, drop: { _, _ in false },
    label: { _, title in Text(title) })
```

`look: .plain`では、文字だけになります。すでにガラスの上にあるバーや、ウィンドウの一番下に置くときに使います。動きは変わりません。

## 良い例と悪い例

### パスは最初から全部渡す

段は、名前ではなく、そこまでの道のり全体で見分けます。`["Home", "Images"]`と`["Home", "Website", "Images"]`の最後は、別の段です。最後の数段だけを渡すと、先頭が変わるたびに、同じフォルダーでも新しい段として扱われます。
