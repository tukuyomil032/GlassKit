# Numbers, transitions and blur

Motion for the rest of your app, so screens move the same way as the glass does.

[API reference](../api/motion.md) · [日本語](../ja/guides/motion.md)

## Rolling numbers

![The digits of a player count and a version roll to their new values](../images/motion-numbers.webp)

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

- `rollingNumber` is for a number. Pass the same value the text shows; the digits roll up or down with it.
- `rollingText` is for text with digits but no single value, such as a version or "3 / 12".
- Both use digits of equal width, so the text does not shake.

## Progress

![A download bar fills while its percentage rolls](../images/motion-percent.webp)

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

You can pass every progress event. The number changes only when the whole percent does, so each roll has time to finish. With `nil` the bar shows that work goes on without saying how much is left.

## Showing and hiding

![Four cards arrive by rising, sliding, growing and clearing out of a blur](../images/motion-transitions.webp)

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

| Animation | For |
| --- | --- |
| `Motion.standard` | Switching screens, showing and hiding parts |
| `Motion.snappy` | Answers to a click or a selection |
| `Motion.spring` | Things that arrive, such as messages and sheet contents |
| `Motion.value` | Numbers and bars |

| Transition | For |
| --- | --- |
| `.motionFade` | Anything, when movement would distract |
| `.motionRise` | Screen content, new rows, errors |
| `.motionSlide(edge:)` | Bars that open from an edge |
| `.motionPop` | Floating buttons |
| `.glassBlur` | Glass that changes shape. Combine it with `.opacity` or a move. |

A transition runs only inside an animation. Change the state in `withAnimation`, or put `.animation(_:value:)` on the container.

## Blur

![The weather text blurs for a moment as the city changes](../images/motion-blur.webp)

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

`glassBlurPulse` blurs the view for a quarter of a second each time the value changes. Use it when the content changes completely and rolling would make no sense.

A change that takes longer needs a longer blur. `hold` keeps it up for that many seconds more, here while the sidebar slides and the page takes its new width:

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

A second change during the hold keeps the blur up and starts the hold over. `radius` sets how strong the blur is.

![The label starts blurred and becomes sharp as the backup goes on](../images/motion-focus.webp)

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

`glassProgressFocus` goes from a slight blur at 0 to sharp at 1.

## Reduce Motion

You do not need to do anything. With the system setting on:

- `Motion` animations become fades of at most 0.15 seconds, and its transitions only fade.
- Glass changes at once, and the blurs are not shown.

`glassAppearance` changes the glass only, not `Motion`. To try the reduced look of `Motion` in a debug build, set `Motion.forceReducedMotion = true`.

## Good and bad

### Match the value and the text

`Text("\(count)").rollingNumber(Double(total))` rolls when `total` changes and jumps when `count` does. Pass the number that is shown.

### Do not write your own duration for one screen

`.easeInOut(duration: 0.5)` on one screen feels different from the rest and does not follow Reduce Motion. Use one of the `Motion` animations.
