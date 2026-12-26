# GlassLiquidBar

ガラスでできたツールバーです。同じグループのボタンは1枚のガラスに載り、ボタンやグループが変わると、ガラスが新しい形へ流れるように変わります。

画面によってボタンが変わるツールバー、検索欄に変わるツールバー、並べ替えられるツールバーに向いています。アイコンを並べるだけなら、[`MorphingBar`](../../api/bars.md#morphingbar)のほうが短く書けます。

[APIリファレンス（英語）](../../api/bars.md#glassliquidbar) · [English](../../guides/liquid-bar.md)

> このページの画像は、macOS 26でAppleのガラスを使ったものです。ウィンドウの上位のビューで一度だけ`.environment(\.glassMeltStyle, .system)`を指定します。詳しくは[2つの描き方](#2つの描き方)を参照してください。

## ボタンとグループ

![「List」と「Grid」を押すと強調が移り、戻る・進むのボタンを引っ張るとガラスが伸びる](../../images/liquid-bar-basic.webp)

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

- `groups`は配列の配列です。内側の配列1つが、1枚のガラスになります。
- `help`はツールチップで、VoiceOverが読み上げる名前にもなります。ボタンの働きを書いてください。
- ボタンの幅は、`width`を渡さなければ36ポイントです。バーの高さは、`height`を渡さなければ34ポイントです。
- 押す、引っ張る、離すの動きは自動で付きます。
- バーは選択状態を持ちません。`mode`のように、ラベルの側で表します。
- `isEnabled: false`にすると、ボタンが薄くなり、クリックに反応しなくなります。

## 検索欄に変える

![検索ボタンが入力欄に変わり、文字を入力して、元のバーに戻る](../../images/liquid-bar-search.webp)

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

別の`groups`を渡すだけで、変化が動きで表示されます。`withAnimation`は不要です。入力欄は、幅の広いラベルを持つボタンとして作ります。ラベルにはどんなビューも置けます。

`universe`には、バーに出る可能性のあるidを、並び順ですべて書きます。消えるボタンは、1つ前のボタンに流れ込みます。

## メニューとポップオーバー

![プラスのボタンからメニューが開いて項目を選び、情報ボタンからポップオーバーが開く](../../images/liquid-bar-menu.webp)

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

1つのボタンの働きは、`action`の実行、`menu`の表示、`popover`の表示のどれか1つです。それぞれに専用のイニシャライザがあります。

> macOS 15と`.custom`の描き方では、メニューとポップオーバーにGlassKit 0.2.2以降が必要です。

## グループを分ける、まとめる

![ゴミ箱のボタンが別のガラスに分かれ、また元のグループに戻る](../../images/liquid-bar-regroup.webp)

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

idを変えずに、ボタンを別のグループへ移します。ガラスがちぎれて分かれ、ボタンを戻すとまた1枚につながります。

## 2つの描き方

![同じバーを並べたもの。customは暗めで、分かれるときに間がくびれる。systemはAppleの明るいガラス](../../images/liquid-bar-melt-styles.webp)

| `glassMeltStyle` | macOS 26 | macOS 15 | 引っ張ると伸びるもの |
| --- | --- | --- | --- |
| `.custom`（標準） | GlassKit独自の形。分かれるときに間がくびれる | 同じ形をマテリアルで描く | 押したボタン |
| `.system` | AppleのLiquid Glass | `.custom`と同じ | グループ全体 |

ほかのLiquid Glassと並べるなら`.system`、macOS 15と26で動きを揃えたいなら`.custom`を選びます。

## 良い例と悪い例

### `universe`にidをすべて書く

`.custom`の描き方と、macOS 15では、`universe`にないボタンの後ろにガラスが描かれません。

| 良い例 | 悪い例 |
| --- | --- |
| ![2つのボタンの両方にガラスがある](../../images/liquid-bar-universe-good.webp) | ![検索ボタンの後ろにガラスがない](../../images/liquid-bar-universe-bad.webp) |

良い例:

<!-- snippet: liquid-bar-universe-good -->
```swift
GlassLiquidBar(groups: [[back], [search]], universe: ["back", "search"])
    .environment(\.glassMeltStyle, .custom)
```

悪い例:

<!-- snippet: liquid-bar-universe-bad -->
```swift
GlassLiquidBar(groups: [[back], [search]], universe: ["back"])
    .environment(\.glassMeltStyle, .custom)
```

macOS 26の`.system`では、この間違いが見た目に出ません。`.environment(\.glassAppearance, GlassAppearance(forcesFallback: true))`を指定して、macOS 15の見た目でも確かめてください。

### idを変えない

バーは`id`でボタンを見分けます。カウンター、配列の番号、`UUID()`から作ったidは、更新のたびに別のボタンとして扱われます。その結果、移動せずに消えて現れ、押している途中の動きも切れます。`"search"`のような決まった名前を使ってください。
