# バーを並べ替えられるようにする

`GlassLiquidBar`を、そのまま編集画面にできます。ボタンをドラッグして、場所やグループを変えたり、バーに足したり、バーから外したりできます。

並び順はアプリが持ちます。バーは、ドラッグ中のボタンがどこに入るかを伝えます。それを受けて並び順を変えるのは、アプリの役目です。

[APIリファレンス（英語）](../../api/bars.md#glassbarediting) · [English](../../guides/customizing.md)

## ボタンを動かす

![Customizeを押したあと、ゴミ箱のボタンを元のグループから最初のグループへドラッグする](../../images/customize-basic.webp)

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

1. `glassBarEditing`を設定すると、編集が始まります。バーが少し持ち上がり、ボタンは押す代わりにドラッグできるようになります。`nil`に戻すと終わります。
2. ドラッグがバーの上にある間、`hover`が呼ばれます。離したあとの並びを表示すると、ボタンが場所を空けます。
3. ドラッグがバーから出ると、`hover`が`nil`で呼ばれます。保存してある並びに戻します。
4. ボタンを離すと、`drop`が呼ばれます。並びはここで保存します。

`GlassBarHover`からは、ドラッグ中のボタン（`dragged`）、その下にあるボタン（`target`）、入る位置（`placement`）が分かります。

| 位置 | ポインターの場所 | 意味 |
| --- | --- | --- |
| `.before` | 対象の左30% | 同じグループの、対象の前に入る |
| `.onto` | ボタンの中央 | 対象のグループに加わる。グループがポインターの方へ伸びる |
| `.after` | 対象の右30% | 同じグループの、対象の後ろに入る |
| `.alone` | スペースの中央 | 1つだけのグループになる |

## ボタンを足す、外す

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

- `glassBarDraggable`を付けたビューは、バーへドラッグできます。idは`hover.dragged`に入り、もともとバーにあったボタンと同じように扱えます。
- バーが自分でボタンを外すことはありません。パレットのようなドロップ先を用意し、並びからidを取り除きます。
- 自分で受け取るドロップでは、`GlassBarDrag.shared.end()`を呼びます。すると、ボタンが溶けるように消えます。
- 初期の並びへまとめて戻したときは、`GlassBarDrag.shared.landed(ids)`を呼びます。ボタンが順番に現れます。

## グループの間のスペース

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

スペースは、何も描かない場所です。編集中は細い線になり、ドラッグできます。ここにボタンを落とすと、新しいグループを作れます（`.alone`）。ボタンと同じように`universe`へ入れ、単独のグループにします。

## 良い例と悪い例

### 保存は`hover`ではなく`drop`でする

`hover`は、1回のドラッグの間に何度も呼ばれます。バーの外でドラッグが終わることもあります。上の例のように、途中の並びは別の状態で持ってください。`hover`で保存してしまうと、バーの外で離してもボタンが移動したままになります。

### 入れる前に、元の場所から外す

ドラッグ中のボタンは、すでにバーにあるかもしれません。`moving(_:)`のように、先に`hover.dragged`を取り除いてから入れます。そうしないと同じidが2つ並び、SwiftUIが区別できなくなります。
