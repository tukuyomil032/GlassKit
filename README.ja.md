# GlassKit

![Swift 6.0](https://img.shields.io/badge/Swift-6.0-F05138?logo=swift&logoColor=white) ![macOS 15+](https://img.shields.io/badge/macOS-15%2B-000000?logo=apple&logoColor=white) [![License: MIT](https://img.shields.io/badge/License-MIT-blue)](LICENSE)

**macOS 15以降のSwiftUI向けLiquid Glassコンポーネントとアニメーション。**

![GlassLiquidBarの動き。ボタンを押して引っ張り、バーが検索欄へ変わり、グループが分かれてまたくっつく](assets/glasskit-loop.webp)

https://github.com/user-attachments/assets/dcf512b9-e1db-4a16-83a3-2637a312816f

[English](README.md) · [日本語](README.ja.md)

GlassKitは、ガラス面や操作コンポーネント、滑らかな動きを備えたmacOSアプリを構築するためのSwift Packageです。

## コンポーネント

- Glass Surface、グループ、ボタン
- カスタマイズ可能な `GlassLiquidBar` と `MorphingBar`
- セグメント選択、選択ボタン、検索欄、テキスト欄
- `GlassBreadcrumbBar`、`GlassTearOff`、ドロップ先のへこみ
- 数値・パーセント表示のアニメーション
- 外観と動きを調整する環境設定

サードパーティ製パッケージへの依存はありません。

## 追加方法

Xcodeで **File → Add Package Dependencies…** を開き、`https://github.com/tukuyomil032/GlassKit.git` を入力します。または、`Package.swift` に追加します。

```swift
dependencies: [
    .package(url: "https://github.com/tukuyomil032/GlassKit.git", from: "0.1.0"),
],
targets: [
    .target(
        name: "MyApp",
        dependencies: [.product(name: "GlassKit", package: "GlassKit")]
    ),
]
```

## 使い方

```swift
import GlassKit
import SwiftUI

struct SearchToolbar: View {
    @State private var section = "Servers"
    @State private var query = ""

    var body: some View {
        VStack(spacing: 12) {
            GlassSegmentedPicker(["Servers", "Worlds"], selection: $section, title: { $0 })
            GlassSearchField(text: $query, prompt: "検索", clearLabel: "消去")
            Button("サーバーを追加", systemImage: "plus") {}
                .glassButtonStyle(prominent: true)
        }
        .padding()
    }
}
```

## ドキュメント

すべての例に画像を付けたガイド、APIリファレンス、間違えやすいところ、AIエージェント向けの規則を[`docs/ja/`](docs/ja/README.md)にまとめています。[はじめ方](docs/ja/getting-started.md)から読んでください。

## 動作環境

- macOS 15以降。Liquid GlassはmacOS 26で表示し、macOS 15では同じViewをマテリアルで表示します。
- ビルドにはXcode 26以降が必要です。ソースがmacOS 26 SDKを使うためです。

## Playground

`./run.sh` でmacOS版Playgroundをビルドして起動できます。部品を1つずつ表示し、外観、視差効果を減らす設定、macOS 15の見た目、速さ、言語（英語と日本語）を切り替えられます。[`Playground/`](Playground) は手元のGlassKitを使う別のパッケージなので、利用するアプリには含まれません。

MIT Licenseで公開しています。詳しくは [LICENSE](LICENSE) を参照してください。
