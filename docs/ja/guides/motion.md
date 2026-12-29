# 数字、画面の切り替え、ぼかし

ガラス以外の部分にも使える動きです。画面全体を、ガラスと同じ調子で動かせます。

[APIリファレンス（英語）](../../api/motion.md) · [English](../../guides/motion.md)

## 数字を回す

![人数とバージョンの数字が、新しい値へ回って変わる](../../images/motion-numbers.webp)

<!-- snippet: motion-numbers -->
```swift
struct PlayerCount: View {
    @State private var players = 8
    @State private var version = "1.2.9"

    var body: some View {
        VStack(spacing: 14) {
            HStack(spacing: 40) {
                Text("\(players) players").rollingNumber(Double(players))
                Text("v\(version)").rollingText(version)
            }
            .font(.title.weight(.semibold))
            Button("Refresh") { (players, version) = (players + 17, "1.3.0") }
                .glassButtonStyle()
        }
    }
}
```

- `rollingNumber`は、数値に使います。表示している数と同じ値を渡すと、増減に合わせて数字が上下に回ります。
- `rollingText`は、バージョンや「3 / 12」のように、1つの数値では表せない文字に使います。
- どちらも数字の幅がそろうので、文字が揺れません。

## 進み具合

![ダウンロードのバーが伸び、パーセントの数字が回る](../../images/motion-percent.webp)

<!-- snippet: motion-percent -->
```swift
struct DownloadProgress: View {
    /// From 0 to 1; nil while the size is unknown.
    let fraction: Double?

    var body: some View {
        RollingPercent(label: "Downloading", fraction: fraction)
            .frame(width: 280)
    }
}
```

進み具合の通知は、全部そのまま渡してかまいません。数字は1%変わるごとにだけ動くので、毎回最後まで回ります。`nil`を渡すと、残りの量を示さずに、作業中であることだけを伝えます。

## 出す、消す

![4枚のカードが、上がる、滑る、広がる、ぼかしが晴れる、の4通りで現れる](../../images/motion-transitions.webp)

<!-- snippet: motion-transitions -->
```swift
struct NoticePanel: View {
    @State private var isShown = false

    var body: some View {
        VStack(spacing: 16) {
            Button(isShown ? "Hide" : "Show") {
                withAnimation(Motion.standard) { isShown.toggle() }
            }
            .glassButtonStyle()
            if isShown {
                HStack(spacing: 14) {
                    card("Rise").transition(.motionRise)
                    card("Slide").transition(.motionSlide(edge: .trailing))
                    card("Pop").transition(.motionPop)
                    card("Blur").transition(.glassBlur.combined(with: .opacity))
                }
            }
        }
        .frame(height: 110, alignment: .top)
    }

    private func card(_ name: String) -> some View {
        Text(name).frame(width: 74, height: 44)
            .background(.background, in: RoundedRectangle(cornerRadius: 10))
    }
}
```

| アニメーション | 使う場面 |
| --- | --- |
| `Motion.standard` | 画面の切り替え、一部を出す・消す |
| `Motion.snappy` | クリックや選択への反応 |
| `Motion.spring` | 通知やシートの中身など、現れるもの |
| `Motion.value` | 数字やバー |

| トランジション | 使う場面 |
| --- | --- |
| `.motionFade` | 動きが邪魔になるところ |
| `.motionRise` | 画面の中身、新しい行、エラー |
| `.motionSlide(edge:)` | 端から出てくるバー |
| `.motionPop` | 浮かんでいるボタン |
| `.glassBlur` | 形が変わるガラス。`.opacity`や移動と組み合わせる |

トランジションは、アニメーションの中でだけ動きます。`withAnimation`の中で状態を変えるか、親のビューに`.animation(_:value:)`を付けてください。

## ぼかし

![都市が変わる間だけ、天気の文字がぼける](../../images/motion-blur.webp)

<!-- snippet: motion-blur -->
```swift
struct WeatherCard: View {
    @State private var city = "Tokyo"

    var body: some View {
        VStack(spacing: 14) {
            Text(city == "Tokyo" ? "Tokyo 18°" : "Oslo 4°")
                .font(.title.weight(.semibold))
                .glassBlurPulse(city)
            Button("Next city") { city = city == "Tokyo" ? "Oslo" : "Tokyo" }
                .glassButtonStyle()
        }
    }
}
```

`glassBlurPulse`は、値が変わるたびに0.25秒だけビューをぼかします。中身がすっかり入れ替わり、数字を回しても意味がないときに使います。

時間のかかる変化には、長めのぼかしが合います。`hold`に秒数を渡すと、その間ぼかしたままにします。次の例では、サイドバーが動いてページの幅が変わる間、ページをぼかします。

<!-- snippet: motion-hold -->
```swift
struct Library<Sidebar: View, Page: View>: View {
    @State private var columns = NavigationSplitViewVisibility.all
    @ViewBuilder let sidebar: Sidebar
    @ViewBuilder let page: Page

    var body: some View {
        NavigationSplitView(columnVisibility: $columns) {
            sidebar
        } detail: {
            page.glassBlurPulse(columns, hold: 0.48)
        }
    }
}
```

ぼかしている途中でもう一度値が変わると、ぼかしたまま時間を数え直します。ぼかしの強さは`radius`で決めます。

![ぼけていたラベルが、バックアップが進むにつれてはっきりする](../../images/motion-focus.webp)

<!-- snippet: motion-focus -->
```swift
struct BackupCard: View {
    let fraction: Double

    var body: some View {
        Label("World backup", systemImage: "externaldrive.fill")
            .font(.title2)
            .glassProgressFocus(fraction)
    }
}
```

`glassProgressFocus`は、0のときに少しぼかし、1に近づくほどはっきりさせます。

## 視差効果を減らす設定

アプリ側ですることはありません。システムの設定がオンのときは、次のように変わります。

- `Motion`のアニメーションは0.15秒以内のフェードになり、トランジションもフェードだけになります。
- ガラスはすぐに切り替わり、ぼかしは出ません。

`glassAppearance`で変わるのはガラスだけで、`Motion`には影響しません。`Motion`の控えめな動きをデバッグ中に試すときは、`Motion.forceReducedMotion = true`にします。

## 良い例と悪い例

### 渡す値と表示をそろえる

`Text("\(count)").rollingNumber(Double(total))`では、`total`が変わったときだけ回り、`count`が変わっても回りません。表示している数を渡してください。

### 1つの画面だけ別の時間にしない

1つの画面だけ`.easeInOut(duration: 0.5)`にすると、ほかの画面と調子が合いません。視差効果を減らす設定にも従いません。`Motion`のアニメーションから選んでください。
