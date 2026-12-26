# はじめ方

GlassKitを追加し、最初の画面を作り、2つの見た目で確かめます。

[目次](README.md) · [English](../getting-started.md)

## 必要なもの

- Xcode 26以降
- macOS 15以降向けのアプリ

macOS 26ではLiquid Glassになります。macOS 15では同じコードがマテリアルになるので、`#available`は要りません。

## パッケージを追加する

Xcodeで「**File → Add Package Dependencies…**」を選び、次のURLを入力します。

```text
https://github.com/tukuyomil032/GlassKit.git
```

`Package.swift`に書く場合は、次のようにします。

```swift
dependencies: [
    .package(url: "https://github.com/tukuyomil032/GlassKit.git", from: "0.2.0")
],
targets: [
    .executableTarget(
        name: "MyApp",
        dependencies: [.product(name: "GlassKit", package: "GlassKit")])
]
```

アプリを作るパッケージには、`platforms: [.macOS(.v15)]`も必要です。

## 最初の画面

![選択欄、検索欄、個数、Addボタン。追加すると個数の数字が回って増える](../images/start-view.webp)

<!-- snippet: start-view -->
```swift
struct ContentView: View {
    @State private var section = "Servers"
    @State private var query = ""
    @State private var count = 3

    var body: some View {
        VStack(spacing: 20) {
            GlassSegmentedPicker(["Servers", "Worlds"], selection: $section, title: { $0 })
            GlassSearchField(text: $query, prompt: "Search \(section.lowercased())", clearLabel: "Clear")
                .frame(width: 260)
            Text("\(count) \(section.lowercased())")
                .font(.title2)
                .rollingNumber(Double(count))
            Button("Add", systemImage: "plus") { count += 1 }
                .glassButtonStyle(prominent: true)
        }
        .padding(40)
        .environment(\.glassMeltStyle, .system)
    }
}
```

それぞれの役割は次のとおりです。

1. `GlassSegmentedPicker`で`section`が変わります。選んだ方へガラスが滑ります。
2. `GlassSearchField`は、`TextField`と同じように使えます。
3. `rollingNumber`は、`count`が変わると数字を回します。
4. `glassButtonStyle`は、ボタンをガラスに載せます。中身は普通の`Button`のままです。
5. `glassMeltStyle`を`.system`にすると、バーでもAppleのガラスを使います。上位のビューで一度だけ指定します。

## 2つの見た目で確かめる

一番外側のビューに、次の1行を一時的に付けます。macOS 15の利用者に見える画面が、macOS 26で表示されます。

```swift
.environment(\.glassAppearance, GlassAppearance(forcesFallback: true))
```

## 次に読むもの

- ツールバーを作るなら、[GlassLiquidBar](guides/liquid-bar.md)
- 自分で部品を作るなら、[ガラス面、グループ、ボタン](guides/surfaces.md)
- 公開する前に、[良い例と悪い例](good-and-bad.md)
