// SPDX-License-Identifier: MIT

import GlassKit
import SwiftUI

/// Every GlassKit part on its own over a colorful backdrop, with switches for
/// the look, the speed and the language.
struct PlaygroundWindow: View {
    @State private var state: PlaygroundState

    init(options: PlaygroundOptions = PlaygroundOptions()) {
        _state = State(initialValue: PlaygroundState(options: options))
        if let language = options.language { PlaygroundStrings.shared.use(language, remembers: false) }
    }

    var body: some View {
        NavigationSplitView {
            List(PlaygroundPart.allCases, selection: $state.part) { part in
                Label(part.title, systemImage: part.symbol).tag(part)
            }
            .navigationSplitViewColumnWidth(220)
        } detail: {
            VStack(alignment: .leading, spacing: 28) {
                PlaygroundControls(state: state)
                Text(state.part.title).font(.title2.weight(.semibold))
                PlaygroundSample(state: state)
                Spacer(minLength: 0)
            }
            .padding(28)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .background { PlaygroundBackdrop() }
        }
        .environment(\.glassAppearance, state.appearance)
        .environment(\.glassPressStyle, state.press.style)
        .environment(\.glassMeltStyle, state.melt.style)
        .preferredColorScheme(state.isDark ? .dark : .light)
        .frame(minWidth: 1000, minHeight: 700)
        .onChange(of: state.reducesMotion) { _, reduces in Motion.forceReducedMotion = reduces }
    }
}

/// The switches that apply to every part.
private struct PlaygroundControls: View {
    @Bindable var state: PlaygroundState

    private var language: Binding<PlaygroundLanguage> {
        Binding(get: { PlaygroundStrings.shared.language }, set: { PlaygroundStrings.shared.use($0) })
    }

    var body: some View {
        HStack(spacing: 18) {
            Toggle(text("controls.dark"), isOn: $state.isDark)
            Toggle(text("controls.reduceMotion"), isOn: $state.reducesMotion)
            Toggle(text("controls.fallback"), isOn: $state.forcesFallback)
            Picker(text("controls.speed"), selection: $state.slowdown) {
                Text(text("controls.speed.normal")).tag(1.0)
                Text(verbatim: "½").tag(2.0)
                Text(verbatim: "¼").tag(4.0)
            }
            .pickerStyle(.segmented)
            .fixedSize()
            Picker(text("controls.language"), selection: language) {
                ForEach(PlaygroundLanguage.allCases) { Text($0.title).tag($0) }
            }
            .fixedSize()
        }
        .toggleStyle(.checkbox)
        .lineLimit(1)
        .padding(10)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
    }
}

/// The part chosen on the left.
private struct PlaygroundSample: View {
    let state: PlaygroundState

    var body: some View {
        switch state.part {
        case .glassMotion: GlassMotionSample(state: state)
        case .tearOff: TearOffSample(state: state)
        case .breadcrumbs: BreadcrumbSample(state: state)
        case .morphingBar: MorphingBarSample()
        case .segmented: SegmentedSample()
        case .search: SearchSample()
        case .choice: ChoiceSample()
        case .buttons: ButtonsSample()
        case .textField: TextFieldSample()
        case .numbers: NumbersSample()
        case .tilt: TiltSample(state: state)
        case .blur: BlurSample(state: state)
        }
    }
}

/// Colorful shapes behind the glass, so blur and refraction show. It takes no
/// input but the color scheme, so it is not drawn again while a part moves.
private struct PlaygroundBackdrop: View {
    @Environment(\.colorScheme) private var colorScheme

    /// Dark under light text and light under dark text, so labels stay readable.
    private var gradient: [Color] {
        colorScheme == .dark
            ? [Color(red: 0.12, green: 0.18, blue: 0.35), Color(red: 0.32, green: 0.12, blue: 0.3)]
            : [Color(red: 0.86, green: 0.91, blue: 1), Color(red: 1, green: 0.88, blue: 0.95)]
    }

    var body: some View {
        ZStack {
            LinearGradient(
                colors: gradient,
                startPoint: .topLeading, endPoint: .bottomTrailing)
            Canvas { context, size in
                let colors: [Color] = [.orange, .green, .blue, .pink, .yellow, .teal]
                for index in 0..<36 {
                    let rect = CGRect(
                        x: CGFloat((index * 97) % 1000) / 1000 * size.width,
                        y: CGFloat((index * 61) % 1000) / 1000 * size.height, width: 140, height: 60)
                    context.fill(
                        Path(roundedRect: rect, cornerRadius: 12),
                        with: .color(colors[index % colors.count].opacity(0.35)))
                }
            }
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }
}
