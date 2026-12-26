# ちぎれるガラスとへこみ

どこから出てきたか、どこへ入るかを見せる、2つの小さな動きです。

[`GlassTearOff`](../../api/motion.md#glasstearoff) · [`glassDropDent`](../../api/motion.md#glassdropdentistargeted) · [English](../../guides/tear-off.md)

## 欄からちぎれるボタン

![メッセージ欄の端から丸いボタンが出て上に浮かび、押すと溶けて戻る](../../images/tear-basic.webp)

<!-- snippet: tear-basic -->
```swift
struct MessageField: View {
    @State private var message = ""
    @State private var isAwayFromEnd = false

    var body: some View {
        VStack(spacing: 20) {
            GlassTearOff(isTorn: isAwayFromEnd) {
                TextField("Message", text: $message)
                    .textFieldStyle(.plain)
                    .padding(.horizontal, 16)
                    .frame(width: 280, height: 40)
            } piece: {
                Button {
                    isAwayFromEnd = false
                } label: {
                    Image(systemName: "arrow.down").frame(maxWidth: .infinity, maxHeight: .infinity)
                        .contentShape(Circle())
                }
                .buttonStyle(.plain)
                .help("Jump to latest")
            }
            Button("Scroll up") { isAwayFromEnd = true }
                .glassButtonStyle()
        }
    }
}
```

- `isTorn`が`true`の間、欄の右端の上にボタンが浮かびます。最新のメッセージへ移るボタンのように、欄に関係はあるけれど、いつもは要らないものに使います。
- どちらのクロージャーでも、ガラスは付けません。`GlassTearOff`が描きます。
- `isSwollen: true`にすると、欄が数ポイント大きくなります。入力中かどうかに合わせて変えます。
- `pieceSize`は、ボタンの幅と高さです。指定しなければ36ポイントです。

## へこむフォルダー

![ファイルを重ねるとフォルダーが沈み、離すとはねて戻る](../../images/dent-basic.webp)

<!-- snippet: dent-basic -->
```swift
struct FolderTile: View {
    @State private var isTargeted = false
    @State private var count = 3

    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: "folder.fill").font(.system(size: 44)).foregroundStyle(.blue)
            Text("Archive (\(count))").font(.callout)
        }
        .padding(8)
        .glassDropDent(isTargeted: isTargeted)
        .dropDestination(for: String.self) { files, _ in
            count += files.count
            return true
        } isTargeted: {
            isTargeted = $0
        }
    }
}
```

`isTargeted`の値を渡します。ドラッグが上にある間は94%に縮み、離れるか落とすと、少し大きくなってから戻ります。どんなドロップ先にも使えます。ガラスは描きません。

## 良い例と悪い例

### 欄の上を空けておく

ちぎれたボタンは、欄の上にあるものに重ねて描かれます。上にあるものを押しのけることはありません。必要なのは、ボタンの大きさに10ポイントを足した高さで、初期の大きさなら46ポイントです。スクロールする場所や、はみ出しを切り取るビューの一番上に欄を置くと、ボタンの一部しか見えません。上に余白を付けてください。
