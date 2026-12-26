# 見た目と動きの設定

環境値で渡す設定です。ウィンドウの上位のビューで一度指定すると、中にあるGlassKitのビューすべてに届きます。

[APIリファレンス（英語）](../../api/appearance.md) · [English](../../guides/appearance.md)

| 環境値 | 初期値 | 変わるもの |
| --- | --- | --- |
| [`glassAppearance`](#macos-15での見た目を確かめる) | システムに従う | macOS 15での見た目、速さ、視差効果を減らす設定 |
| [`glassMeltStyle`](liquid-bar.md#2つの描き方) | `.custom` | バーと、ちぎれるガラスの描き方 |
| [`glassPressStyle`](#押したときの動き) | `.spring` | 押している間のガラスの動き |
| [`glassHaptics`](#触覚) | `false` | トラックパッドの触覚 |
| [`glassSegmentedPickerStyle`](choosing.md#標準の部品を使う) | `.glassKit` | セグメントの描き方 |

## macOS 15での見た目を確かめる

![左がLiquid Glass、右がmacOS 15で使われるマテリアル](../../images/look-fallback.webp)

<!-- snippet: look-fallback -->
```swift
struct FallbackPreview: View {
    var body: some View {
        HStack(spacing: 40) {
            sample
            sample.environment(\.glassAppearance, GlassAppearance(forcesFallback: true))
        }
    }

    private var sample: some View {
        VStack(spacing: 12) {
            GlassSegmentedPicker(["Day", "Week"], selection: .constant("Day"), title: { $0 })
            Button("Save") {}.glassButtonStyle(prominent: true)
        }
    }
}
```

`forcesFallback`を使うと、macOS 15の利用者に見える画面を、macOS 26で表示できます。別のMacは要らないので、どの画面もこの方法で確かめてください。

## ゆっくり動かす

![グループが4分の1の速さで分かれ、またくっつく](../../images/look-slow.webp)

<!-- snippet: look-slow -->
```swift
struct SlowBar: View {
    var body: some View {
        EditBar()
            .environment(\.glassAppearance, GlassAppearance(slowdown: 4))
    }
}
```

`slowdown: 4`にすると、GlassKitの動きが4分の1の速さになります。形の変わり方を確かめるときに便利です。`reducesMotion: true`にすると、システムの設定にかかわらず動きを止めます。公開するアプリでは、どちらも指定しません。

## 押したときの動き

![左のボタンは引っ張るとふくらんで伸び、右のボタンはほとんど動かない](../../images/look-press.webp)

<!-- snippet: look-press -->
```swift
struct PressStyles: View {
    var body: some View {
        HStack(spacing: 30) {
            Button("Spring") {}.glassButtonStyle()
            Button("System") {}.glassButtonStyle()
                .environment(\.glassPressStyle, .system)
        }
        .controlSize(.large)
    }
}
```

`.spring`は、ふくらみ、光り、伸びるGlassKitの動きです。`.system`ではmacOSに任せるため、ポインターで押してもガラスはほとんど動きません。標準のボタンと同じ感触にしたいときは`.system`を選びます。

## 触覚

<!-- snippet: look-haptics -->
```swift
struct SettingsAwareBar<Content: View>: View {
    @AppStorage("haptics") private var haptics = false
    @ViewBuilder let content: Content

    var body: some View {
        content.environment(\.glassHaptics, haptics)
    }
}
```

最初はオフです。オンにすると、ガラスがちぎれたとき、ドラッグ中のボタンがグループに引き寄せられたとき、フォルダーがへこんだときに、感圧タッチトラックパッドで軽い手応えが返ります。0.15秒以内に続いたものは1回にまとめます。利用者が切り替えられる設定を用意してください。

## 自分で作る部品

<!-- snippet: look-own -->
```swift
struct Badge: View {
    let text: String
    @Environment(\.glassAppearance) private var appearance

    var body: some View {
        Text(text)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .glassSurface(Capsule())
            // The material needs a clearer edge than real glass does.
            .overlay { if !appearance.usesLiquidGlass { Capsule().strokeBorder(.secondary) } }
    }
}
```

`glassSurface`は、最初から設定に従います。macOS 15で何かを足したいときは、`glassAppearance`を読みます。`usesLiquidGlass`は、macOS 15でも、代わりの見た目を強制したときでも`false`になります。`#available(macOS 26, *)`では、強制したときを見分けられません。

GlassKitのバーと大きさをそろえるには、`toolbarHeight`や`groupGap`など、[`GlassTuning`](../../api/appearance.md#glasstuning)の値を使います。どれも定数なので、変えることはできません。

## 良い例と悪い例

### 環境値は上位のビューに付ける

環境値は、付けたビューの中にだけ届きます。`Bar().environment(\.glassHaptics, true)`で変わるのは、そのバーだけです。ポップオーバーとシートは、開いたビューの環境値を引き継ぎます。別のウィンドウには届かないので、そちらでも指定してください。
