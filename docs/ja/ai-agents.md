# AIエージェント向け

Claude CodeやCodexなど、コードを書くAIエージェント向けの規則とプロンプトです。規則を一度プロジェクトに貼っておけば、あとは短いプロンプトで済みます。

[目次](README.md) · [English](../ai-agents.md)

## 貼り付ける規則

`CLAUDE.md`や`AGENTS.md`など、エージェントが読むファイルに貼ります。

```markdown
## GlassKit

このアプリは、macOS 15以降のガラスの部品にGlassKit（https://github.com/tukuyomil032/GlassKit）を使う。
部品を初めて使う前に https://github.com/tukuyomil032/GlassKit/blob/main/docs/ja/README.md を読み、
引数は docs/api で確かめる。引数の名前を推測しない。

- ボタンは`.glassButtonStyle()`。主な操作1つだけ`prominent: true`にする。
- 押せる自作の形は`.glassPressSurface(shape)`。押さないものは`.glassSurface(shape)`。
- `glassEffect`を直接呼ばない。見た目のために`#available(macOS 26, *)`を書かない。GlassKitが自動で切り替える。
- ガラスの上にガラスを重ねない。
- `GlassLiquidBar`では、出る可能性のあるidをすべて`universe`に書く。idは決まった文字列にする。
- `.environment(\.glassMeltStyle, .system)`は、ウィンドウの上位のビューで一度だけ指定する。
- アニメーションは`Motion.standard`、`.snappy`、`.spring`、`.value`から選ぶ。独自の時間を指定しない。
- アイコンだけのボタンには、必ず`help`か`title`を付ける。
- どの画面も`.environment(\.glassAppearance, GlassAppearance(forcesFallback: true))`でも確かめる。
```

## どの部品を使うか

| 作りたいもの | 部品 |
| --- | --- |
| メニュー、検索欄、並べ替えのあるツールバー | `GlassLiquidBar` |
| アイコンのボタンのグループ | `MorphingBar` |
| いつも見えている2〜5個の選択肢 | `GlassSegmentedPicker` |
| 多い選択肢、または狭い場所 | `GlassChoiceButton` |
| 検索、文字の入力 | `GlassSearchField`, `GlassTextField` |
| パス | `GlassBreadcrumbBar` |
| 変わる数字 | `rollingNumber`, `RollingPercent` |
| ドロップ先 | `glassDropDent` |

## プロンプトの例

`<>`の中は、自分のアプリに合わせて書き換えてください。

### アプリにGlassKitを入れる

```text
このアプリに、Swiftパッケージ https://github.com/tukuyomil032/GlassKit.git （0.2.0以降）を追加してください。
先に、そのリポジトリの docs/getting-started.md と docs/good-and-bad.md を読んでください。
そのあと、<設定ウィンドウ>のボタン、選択欄、テキスト欄をGlassKitに置き換えてください。ほかの部分は変えないでください。
部品の動作は変えないでください。アプリをビルドし、今回の変更で出た警告をすべて直してください。
```

確かめること：アプリがビルドでき、部品が今までどおり動き、macOS 15の見た目を強制しても画面が崩れない。

### ツールバーを作る

```text
<書類ウィンドウ>のツールバーを、GlassLiquidBarで作ってください。先に、GlassKitの docs/guides/liquid-bar.md を読んでください。
グループは、<戻ると進む> | <共有> | <検索> です。
検索を押すと、バーが検索欄と戻るボタンに変わるようにしてください。
idは固定し、すべてuniverseに書いてください。
```

確かめること：`.glassMeltStyle`を`.custom`にしても全部のボタンにガラスがあり、検索を開くとガラスが入れ替わらずに動く。

### 並べ替えられるようにする

```text
GlassKitの docs/guides/customizing.md のとおりに、<ツールバー>を並べ替えられるようにしてください。
並びは<UserDefaults>に持ち、dropのときだけ保存してください。使っていないボタンを並べたパレットと、
初期の並びに戻すボタンを付けてください。ボタンを動かす関数のテストも書いてください。
```

確かめること：バーの外で離しても並びが変わらず、アプリを開き直しても並びが残っている。

### 自作のガラスを置き換える

```text
このプロジェクトで、見た目のために使っている glassEffect、GlassEffectContainer、#available(macOS 26, *) をすべて探してください。
GlassKitの docs/guides/surfaces.md のとおりに置き換えてください。変えた場所と、残した場所とその理由を一覧にしてください。
```

確かめること：プロジェクトを`glassEffect`で検索し、残っているものがエージェントの一覧に載っている。

### 動きをそろえる

```text
<Sourcesフォルダー>のアニメーションの時間指定を、GlassKitのMotionのアニメーションとトランジションに置き換えてください。
docs/guides/motion.md の表に従って選んでください。画面上で変わる数字には、rollingNumberかrollingTextを付けてください。
今アニメーションがないところには足さないでください。
```

確かめること：システム設定で「視差効果を減らす」をオンにすると、滑る動きも広がる動きもなくなる。

### 見直してもらう

```text
<この画面>を、GlassKitの docs/good-and-bad.md と見比べてください。表の行ごとに、守れているかどうかを、
ファイル名と行番号を付けて答えてください。まだ何も変えないでください。
```
