# GlassKit

![Swift 6.2](https://img.shields.io/badge/Swift-6.2-F05138?logo=swift&logoColor=white) ![macOS 26+](https://img.shields.io/badge/macOS-26%2B-000000?logo=apple&logoColor=white) [![License: MIT](https://img.shields.io/badge/License-MIT-blue)](LICENSE)

**macOS 26以降のSwiftUI向けLiquid Glassコンポーネントとアニメーション。**

[English](README.md) · [日本語](README.ja.md)

GlassKitは、ガラス面や操作コンポーネント、滑らかな動きを備えたmacOSアプリを構築するためのSwift Packageです。

## コンポーネント

- Glass Surface、グループ、ボタン
- カスタマイズ可能な `GlassLiquidBar` と `MorphingBar`
- セグメント選択、選択ボタン、検索欄、テキスト欄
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

## 動作環境

- macOS 26以降
- Swift 6.2以降（Xcode 26以降）

## Playground

`./run.sh` でmacOS版Playgroundをビルドして起動できます。アプリのモック画面や部品ごとのプレビューを操作しながら、Inspectorで値を調整できます。独自のSwiftUIサンプルは [`Playground/Sources/GlassKitPlayground/Samples/CustomSample.swift`](Playground/Sources/GlassKitPlayground/Samples/CustomSample.swift) に追加し、再ビルドして確認してください。

MIT Licenseで公開しています。詳しくは [LICENSE](LICENSE) を参照してください。
