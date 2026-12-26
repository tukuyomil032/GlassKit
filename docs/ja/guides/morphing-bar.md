# MorphingBar

アイコンのボタンを、グループごとにガラスへ載せて並べるバーです。グループは、現れるときに隣から生えてきて、消えるときに隣へ戻ります。

ボタンに必要なのは、名前と記号だけです。メニューや検索欄を入れたいとき、並べ替えたいときは、[`GlassLiquidBar`](liquid-bar.md)を使います。

[APIリファレンス（英語）](../../api/bars.md#morphingbar) · [English](../../guides/morphing-bar.md)

## グループを出し入れする

![選択ボタンを押すとCopyとDeleteのグループが加わり、もう一度押すと溶けて戻る](../../images/morphing-basic.webp)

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

- 項目が空のグループは表示されません。グループは全部書いておき、今使わないものを空にできます。
- `title`はツールチップになり、VoiceOverでも読み上げられます。画面には描かれません。
- `isEnabled: false`にすると、ボタンが薄くなり、押せなくなります。

## ポップオーバーを開く

![Infoを押すと、ボタンの下にポップオーバーが開く](../../images/morphing-popover.webp)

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

`popover`を渡したボタンは、押すとポップオーバーを開きます。このとき`action`は呼ばれません。開閉の状態はアプリが持つので、コードから閉じることもできます。

## どちらのバーを使うか

| | `MorphingBar` | `GlassLiquidBar` |
| --- | --- | --- |
| ボタンの中身 | 名前とSF Symbol | どのビューでも可 |
| メニュー | なし | あり |
| 検索欄のような幅の広い項目 | なし | あり |
| 並べ替え | なし | あり |
| macOS 15でくっつく | いいえ。大きさと濃さが変わる | はい |
| 出る可能性のあるidを全部書く | 不要 | `universe`に必要 |

## 良い例と悪い例

### グループのidを変えない

`"selection"`のように、役割で名前を付けます。ガラスはidで追いかけます。更新のたびに新しいidにすると、形が変わる代わりに、グループが消えて別のグループが現れます。
