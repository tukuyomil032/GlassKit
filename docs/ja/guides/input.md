# 文字の入力

ガラスの検索欄とテキスト欄です。どちらも、入力中はアクセントカラーの枠が付き、クリックすると少しふくらみます。

[APIリファレンス（英語）](../../api/controls.md) · [English](../../guides/input.md)

## 検索欄

![berryと入力するとBlueberryだけが残り、消去ボタンを押すと全部戻る](../../images/input-search.webp)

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

- `text`は1文字ごとに変わるので、入力に合わせて一覧を絞り込めます。
- 消去ボタンは、文字があるときだけ出ます。`clearLabel`は、VoiceOverが読む名前です。
- `onSubmit`は、Returnを押すと呼ばれます。時間のかかる検索や、通信をする検索に使います。

## テキスト欄

![名前を入力し、Returnで保存する](../../images/input-text.webp)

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

最初の引数は、何も入力していないときに出る文字です。VoiceOverが読む欄の名前にもなるので、短く分かりやすくします。

## バーの中の検索欄

ツールバーのボタンを検索欄に変えたいときは、`GlassLiquidBar`の幅の広い項目として作ります。[検索欄に変える](liquid-bar.md#検索欄に変える)を参照してください。

## 良い例と悪い例

### 幅を決める

どちらの欄も、与えられた幅いっぱいに広がります。広いウィンドウでは、とても長いカプセルになります。`.frame(width: 240)`や`.frame(maxWidth: 320)`を付けてください。

### ガラスをもう1枚付けない

欄は自分でガラスを描きます。`GlassSearchField(…).glassSurface(Capsule())`とすると、ガラスの上にガラスが重なり、外側だけが欄と一緒にふくらまなくなります。
