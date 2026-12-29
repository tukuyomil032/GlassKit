# ガラス面、グループ、ボタン

ガラスそのものを扱うページです。どんなビューでもガラスに載せられます。近づいたガラス同士をくっつけたり、押すとふくらんで伸びるボタンを作ったりできます。

自分で部品を作るときは、ここから読んでください。すぐに使える部品は、[選択](choosing.md)、[入力](input.md)、[バー](liquid-bar.md)で紹介しています。

[APIリファレンス（英語）](../../api/surfaces.md) · [English](../../guides/surfaces.md)

## ビューをガラスに載せる

![角の丸いガラスに載ったラベルと、緑のカプセルに載ったラベル](../../images/surface-basic.webp)

<!-- snippet: surface-basic -->
```swift
struct NowPlaying: View {
    var body: some View {
        HStack(spacing: 12) {
            Label("Morning Mix", systemImage: "music.note")
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .glassSurface(RoundedRectangle(cornerRadius: 14, style: .continuous))
            Label("Online", systemImage: "checkmark")
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .glassSurface(Capsule(), tint: .green.opacity(0.6))
        }
    }
}
```

- `glassSurface`には、どの`Shape`でも渡せます。ガラスは載せたビューと同じ大きさになるので、余白は先に付けます。
- `tint`でガラスに色を付けます。不透明度を下げると、軽い見た目を保てます。
- macOS 15では、同じコードが、細い縁と影の付いたマテリアルになります。

この方法で作った面は、ポインターに反応しません。押すものには、次の2つのどちらかを使います。

## ボタン

![Cancelを引っ張ると伸び、Exportを押すとメニューが開く。Saveはアクセントカラーで塗られている](../../images/surface-buttons.webp)

<!-- snippet: surface-buttons -->
```swift
struct ReportActions: View {
    @State private var status = "Edited"

    var body: some View {
        VStack(spacing: 14) {
            Text(status).foregroundStyle(.secondary)
            HStack(spacing: 10) {
                Button("Cancel") { status = "Cancelled" }
                Menu("Export") {
                    Button("PDF") { status = "Exported as PDF" }
                    Button("CSV") { status = "Exported as CSV" }
                }
                Button("Save") { status = "Saved" }
                    .glassButtonStyle(prominent: true)
            }
            .glassButtonStyle()
            .controlSize(.large)
        }
    }
}
```

- `glassButtonStyle()`を親のビューに1つ付けると、中のボタンとメニューすべてに適用されます。ボタンごとに変えることもできます。
- `prominent: true`は、ボタンをアクセントカラーで塗ります。主な操作1つだけに使います。
- 大きさは、標準のボタンと同じく`controlSize`で決めます。
- macOS 15では標準の枠付きボタンになり、押したときの動きは付きません。

## 自分で決めた形

![再生ボタンが、押している間ふくらみ、ポインターの方へ伸びて、離すと元に戻る](../../images/surface-press.webp)

<!-- snippet: surface-press -->
```swift
struct PlayButton: View {
    @State private var isPlaying = false

    var body: some View {
        Button {
            isPlaying.toggle()
        } label: {
            Image(systemName: isPlaying ? "pause.fill" : "play.fill")
                .font(.title2)
                .frame(width: 56, height: 56)
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .glassPressSurface(Circle())
        .help("Play")
    }
}
```

`glassPressSurface`は、ボタン全体の外側に付けます。ガラスと動きだけを描き、処理は中のボタンがそのまま行います。押している間、ガラスは中身の後ろで広がるので、周りのビューは動きません。

| 引数 | 使う場面 |
| --- | --- |
| `stretches: false` | テキスト欄。ふくらみますが、ドラッグは文字の選択になります。 |
| `limits` | 枠の中に置くガラス。各辺が外へ動ける量を決めます。指定しなければ、左右は5ポイントで止まります。 |
| `ids` | `glassScriptedPress`を使い、コードから押した動きを再生するとき。 |

## 傾くカード

![カードがポインターの方へ傾いて光を受け、Playを押すと縁が青くなる](../../images/surface-tilt.webp)

<!-- snippet: surface-tilt -->
```swift
struct AlbumCard: View {
    @State private var isSelected = false

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Morning Mix", systemImage: "music.note").font(.headline)
            Text("24 songs, 1 hour 32 minutes").foregroundStyle(.secondary)
            Button("Play", systemImage: "play.fill") { isSelected = true }
                .glassButtonStyle(prominent: true)
        }
        .padding(18)
        .glassTilt(in: RoundedRectangle(cornerRadius: 16, style: .continuous), isSelected: isSelected)
    }
}
```

- ポインターのある側が、最大で`degrees`（指定しなければ4度）沈みます。浮いた側には光が当たります。
- `isSelected`で、縁をアクセントカラーにします。
- カードの上のボタンは、傾いている間も押せます。
- このカードのガラスは、GlassKitが描いています。標準のLiquid Glassは、ビューを傾けても平らなままだからです。macOS 15でも同じ見た目になります。
- 「視差効果を減らす」がオンのときは傾かず、光だけがポインターを追います。

## くっつくガラス

![2つの丸いガラスが1つにくっつき、また離れる](../../images/surface-group.webp)

<!-- snippet: surface-group -->
```swift
struct MeltingPair: View {
    @State private var isApart = false

    var body: some View {
        GlassGroup(spacing: 16) {
            HStack(spacing: isApart ? 40 : 0) {
                piece("star.fill", help: "Favorite")
                piece("heart.fill", help: "Like")
            }
        }
        .animation(Motion.spring, value: isApart)
    }

    private func piece(_ symbol: String, help: String) -> some View {
        Button {
            isApart.toggle()
        } label: {
            Image(systemName: symbol).frame(width: 48, height: 48).contentShape(Circle())
        }
        .buttonStyle(.plain)
        .glassSurface(Circle())
        .help(help)
    }
}
```

- macOS 26では、`GlassGroup`の中で`spacing`ポイントより近づいたガラスがくっつきます。
- ガラスの間隔をアニメーションさせると、くっつき方も一緒に変わります。
- macOS 15では、動きは同じですが、それぞれの縁は残ります。どちらでもくっつけたいときは、[`GlassLiquidBar`](liquid-bar.md#2つの描き方)を使います。

## 良い例と悪い例

### 押すものには、反応するガラスを使う

良い例です。

<!-- snippet: surface-press-good -->
```swift
Button("Open", action: open)
    .glassButtonStyle()
```

悪い例です。

<!-- snippet: surface-press-bad -->
```swift
Button("Open", action: open)
    .buttonStyle(.plain)
    .padding(.horizontal, 12)
    .padding(.vertical, 5)
    .glassSurface(Capsule())
```

悪い例も、見た目はボタンで、押せば動作します。ただし、押してもガラスは動きません。`glassSurface`はガラスを描くだけだからです。

### ガラスの上にガラスを重ねない

`glassSurface`を付けたビューの上に、`glassButtonStyle()`のボタンを置かないでください。ガラスが2枚重なると、縁が見分けにくくなります。`GlassGroup`の中にボタンを並べるか、1枚の面の上に普通のボタンを置きます。
