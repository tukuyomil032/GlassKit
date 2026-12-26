# GlassKitのドキュメント

[English](../README.md)

載せているコードは、すべてビルドして確かめています。画像は、そのコードを実際に動かして撮ったものです。

## はじめに

- [はじめ方](getting-started.md)：パッケージを追加し、最初の画面を作る
- [良い例と悪い例](good-and-bad.md)：間違えやすいところのまとめ
- [AIエージェント向け](ai-agents.md)：プロジェクトに貼る規則と、プロンプトの例

## ガイド

| やりたいこと | ガイド |
| --- | --- |
| ビューをガラスに載せる、ボタンの見た目を変える | [ガラス面、グループ、ボタン](guides/surfaces.md) |
| 形が変わるツールバーを作る | [GlassLiquidBar](guides/liquid-bar.md) |
| ツールバーを並べ替えられるようにする | [バーを並べ替えられるようにする](guides/customizing.md) |
| アイコンのボタンをグループで並べる | [MorphingBar](guides/morphing-bar.md) |
| いくつかの中から1つを選ぶ | [1つを選ぶ](guides/choosing.md) |
| 文字や検索語を入力する | [文字の入力](guides/input.md) |
| パスを表示する | [GlassBreadcrumbBar](guides/breadcrumbs.md) |
| 欄からボタンを出す、ドロップ先を示す | [ちぎれるガラスとへこみ](guides/tear-off.md) |
| 数字を回す、画面を切り替える | [数字、画面の切り替え、ぼかし](guides/motion.md) |
| macOS 15での見た目を確かめる、速さや押し心地を変える | [見た目と動きの設定](guides/appearance.md) |

## 詳しい資料

- [APIリファレンス（英語）](../api/README.md)：公開している型とモディファイアの一覧
- [仕組み](how-it-works.md)：ガラスがくっつく、伸びる、macOS 15で置き換わる仕組み

部品を自分で触って試すには、このリポジトリで`./run.sh`を実行します。Playgroundが開きます。
