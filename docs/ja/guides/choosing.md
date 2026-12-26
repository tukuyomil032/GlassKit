# 1つを選ぶ

値を1つ選ぶ部品は3つあります。

| 部品 | 使う場面 |
| --- | --- |
| [`GlassSegmentedPicker`](#セグメント) | 短い選択肢が2〜5個で、いつも見せておきたい |
| [`GlassChoiceButton`](#一覧を開くボタン) | 選択肢が多い、または場所が狭い |
| [`GlassChoiceList`](#自分で作るポップオーバー) | ポップオーバーに選択肢以外のものも入れたい |

[APIリファレンス（英語）](../../api/controls.md) · [English](../../guides/choosing.md)

## セグメント

![押したセグメントへガラスが滑り、ドラッグするとポインターについてくる](../../images/choose-segments.webp)

<!-- snippet: choose-segments -->
```swift
struct RangePicker: View {
    @State private var range = "Week"

    var body: some View {
        GlassSegmentedPicker(["Day", "Week", "Month"], selection: $range, title: { $0 })
    }
}
```

選択肢には、`Hashable`な値を何でも使えます。`title`で文字に変えます。クリックでも、帯の上のドラッグでも選べます。

### 記号だけにする

![格子、一覧、カラムの記号が並んだ選択欄](../../images/choose-symbols.webp)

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

`showsTitles: false`にすると、名前はツールチップとVoiceOverの読み上げに使われます。`symbol`を渡さないときは、名前がいつも表示されます。

### 標準の部品を使う

ウィンドウのツールバーでは、Apple標準のセグメントを使いたいこともあります。`style: .system`を渡すか、`.environment(\.glassSegmentedPickerStyle, .system)`で画面全体に設定します。ツールバー以外の場所では、標準の部品はガラスにならず、アクセントカラーで塗られます。そこでは初期値のまま使ってください。macOS 15では、`.system`にしても初期値と同じ描き方になります。

## 一覧を開くボタン

![押すと見出しが2つある一覧が開き、Modifiedを選ぶとボタンの表示が変わる](../../images/choose-button.webp)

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

- ボタンには今の値が出ます。一覧では、その値にチェックが付きます。
- 矢印キーで移動し、Returnで選び、Escapeで閉じることもできます。
- `section`で、選択肢の見出しを返します。見出しがいらないときは省略します。

## 自分で作るポップオーバー

![3つのテーマと、その下のリンクが入ったポップオーバー](../../images/choose-list.webp)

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

`GlassChoiceList`は一覧だけの部品です。値の変更も、ポップオーバーを閉じる処理もしません。どちらもクロージャーの中で行います。

## 良い例と悪い例

### 選択肢は見出しごとにまとめる

見出しは、1つ前の選択肢と`section`が変わるところに出ます。`Name`、`Created`、`Kind`の順に並べると、「File」の見出しが2回出ます。同じ見出しの選択肢は続けて並べてください。

### 選択肢ごとに違う値にする

選択肢は値で見分けます。同じ値が2つあると同じ場所として扱われ、どちらが選ばれているか決められません。enumやidを値にして、表示する文字は`title`で作ります。
