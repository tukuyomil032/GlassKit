// SPDX-License-Identifier: MIT

import GlassKit
import SwiftUI

struct PreviewCanvas: View {
    @Bindable var state: PlaygroundState

    private var page: PlaygroundPage { state.selectedPage ?? .glassSurface }

    var body: some View {
        ZStack {
            PlaygroundBackdrop()

            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(page.title)
                            .font(.largeTitle.weight(.semibold))
                        Text(page.summary)
                            .font(.callout)
                            .foregroundStyle(.secondary)
                    }

                    if page.isAppPreview {
                        AppMockupPreview(state: state, page: page)
                    } else {
                        SampleCard {
                            sample
                        }
                    }
                }
                .frame(maxWidth: page.isAppPreview ? 1320 : 960, alignment: .leading)
                .frame(maxWidth: .infinity, alignment: .topLeading)
                .padding(32)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        }
        .animation(.snappy(duration: 0.24), value: page)
    }

    @ViewBuilder
    private var sample: some View {
        switch page {
        case .pluginLibrary, .fileBrowser, .documentEditor:
            EmptyView()
        case .glassSurface:
            SurfaceSample(state: state)
        case .buttons:
            ButtonsSample(state: state)
        case .pressMotion:
            PressMotionSample(state: state)
        case .liquidBar:
            LiquidBarSample(state: state)
        case .morphingBar:
            MorphingBarSample(state: state)
        case .segmentedPicker:
            SegmentedPickerSample(state: state)
        case .searchField:
            SearchFieldSample(state: state)
        case .choiceButton:
            ChoiceButtonSample(state: state)
        case .textField:
            TextFieldSample(state: state)
        case .rollingValues:
            RollingValuesSample(state: state)
        case .customSample:
            CustomSample()
        }
    }
}

private struct SampleCard<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        content
            .frame(maxWidth: .infinity, minHeight: 320, alignment: .center)
            .padding(36)
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .stroke(.white.opacity(0.1), lineWidth: 1)
            }
            .shadow(color: .black.opacity(0.15), radius: 24, y: 12)
    }
}

private struct PlaygroundBackdrop: View {
    private let colors: [Color] = [.blue, .pink, .orange, .teal, .purple, .green]

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                LinearGradient(
                    colors: [Color(red: 0.08, green: 0.13, blue: 0.25), Color(red: 0.25, green: 0.12, blue: 0.27)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )

                Canvas { context, size in
                    for index in 0..<24 {
                        let originX = CGFloat((index * 97) % 1000) / 1000 * size.width
                        let originY = CGFloat((index * 61) % 1000) / 1000 * size.height
                        let rect = CGRect(x: originX, y: originY, width: 150, height: 66)
                        context.fill(
                            Path(roundedRect: rect, cornerRadius: 14),
                            with: .color(colors[index % colors.count].opacity(0.24))
                        )
                    }
                }
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }
}

private struct SurfaceSample: View {
    @Bindable var state: PlaygroundState

    var body: some View {
        VStack(spacing: 24) {
            Text("Liquid Glass")
                .font(.title2.weight(.semibold))
                .frame(width: 260, height: 88)
                .glassSurface(
                    state.surfaceShape.shape, interactive: state.surfaceIsInteractive, tint: state.surfaceTint.color)

            HStack(spacing: 10) {
                Label(state.surfaceShape.title, systemImage: "square.on.circle")
                Text("·")
                Text(state.surfaceIsInteractive ? "Interactive" : "Static")
                Text("·")
                Text(state.surfaceTint.title)
            }
            .font(.callout)
            .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

private struct ButtonsSample: View {
    @Bindable var state: PlaygroundState

    var body: some View {
        VStack(spacing: 18) {
            HStack(spacing: 12) {
                Button("Save", systemImage: "square.and.arrow.down") {}
                    .controlSize(state.buttonSize.controlSize)
                    .glassButtonStyle(prominent: state.isButtonProminent)

                Button("Cancel", systemImage: "xmark") {}
                    .controlSize(state.buttonSize.controlSize)
                    .glassButtonStyle()
            }
            .disabled(!state.isButtonEnabled)

            Text("Prominent · \(state.buttonSize.title) · \(state.isButtonEnabled ? "Enabled" : "Disabled")")
                .font(.callout)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

private struct PressMotionSample: View {
    @Bindable var state: PlaygroundState

    private let pressID = "playground.press-preview"

    var body: some View {
        VStack(spacing: 20) {
            Text(state.simulatesPress ? "Scripted press" : "Press or drag this control")
                .font(.headline)

            Label("GlassKit", systemImage: "drop.fill")
                .font(.title3.weight(.semibold))
                .frame(width: 220, height: 72)
                .glassPressSurface(Capsule(), ids: [pressID], tracksPointer: !state.simulatesPress)
                .environment(
                    \.glassScriptedPress,
                    state.simulatesPress
                        ? GlassScriptedPress(id: pressID, drag: CGSize(width: state.pressDragDistance, height: 0))
                        : nil
                )

            Text("Style: \(state.pressStyle.rawValue.capitalized)")
                .font(.callout)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

private struct LiquidBarSample: View {
    @Bindable var state: PlaygroundState

    private let universe = ["back", "forward", "add", "search", "more"]

    private var navigationSlots: [GlassBarSlot] {
        var slots = [GlassBarSlot(id: "back", help: "Back") { Image(systemName: "chevron.left") }]
        slots.append(GlassBarSlot(id: "forward", help: "Forward") { Image(systemName: "chevron.right") })
        return slots
    }

    private var actionSlots: [GlassBarSlot] {
        var slots = [GlassBarSlot(id: "add", help: "Add") { Image(systemName: "plus") }]
        if state.showsSearchSlot {
            slots.append(GlassBarSlot(id: "search", help: "Search") { Image(systemName: "magnifyingglass") })
        }
        slots.append(GlassBarSlot(id: "more", help: "More") { Image(systemName: "ellipsis") })
        return slots
    }

    private var groups: [[GlassBarSlot]] {
        var groups = [[GlassBarSlot]]()
        if state.showsNavigationSlots { groups.append(navigationSlots) }
        if state.showsActionSlots { groups.append(actionSlots) }
        return groups
    }

    var body: some View {
        VStack(spacing: 18) {
            GlassLiquidBar(groups: groups, universe: universe, height: 44)
                .padding(.vertical, 12)

            Text("Change slot visibility in the Inspector to animate the layout.")
                .font(.callout)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

private struct MorphingBarSample: View {
    @Bindable var state: PlaygroundState
    @State private var lastAction = "Select a toolbar action"

    private var navigationItems: [GlassBarItem] {
        var items = [GlassBarItem(id: "back", title: "Back", symbol: "chevron.left") { lastAction = "Back" }]
        items.append(GlassBarItem(id: "forward", title: "Forward", symbol: "chevron.right") { lastAction = "Forward" })
        return items
    }

    private var editingItems: [GlassBarItem] {
        var items = [GlassBarItem(id: "edit", title: "Edit", symbol: "pencil") { lastAction = "Edit" }]
        items.append(GlassBarItem(id: "share", title: "Share", symbol: "square.and.arrow.up") { lastAction = "Share" })
        return items
    }

    private var groups: [GlassBarGroup] {
        var groups = [GlassBarGroup]()
        if state.showsPrimaryMorphGroup { groups.append(GlassBarGroup(id: "navigation", items: navigationItems)) }
        if state.showsSecondaryMorphGroup { groups.append(GlassBarGroup(id: "editing", items: editingItems)) }
        return groups
    }

    var body: some View {
        VStack(spacing: 18) {
            MorphingBar(groups: groups)
                .padding(.vertical, 12)

            Text(lastAction)
                .font(.callout)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

private struct SegmentedPickerSample: View {
    @Bindable var state: PlaygroundState

    private let options = ["Browse", "Activity", "Settings"]

    var body: some View {
        VStack(spacing: 18) {
            GlassSegmentedPicker(
                options,
                selection: $state.selectedSegment,
                title: { $0 },
                symbol: { symbol(for: $0) },
                showsTitles: state.showsSegmentTitles
            )

            Text("Selected: \(state.selectedSegment)")
                .font(.callout)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }

    private func symbol(for option: String) -> String {
        switch option {
        case "Browse": "square.grid.2x2"
        case "Activity": "clock"
        default: "gearshape"
        }
    }
}

private struct SearchFieldSample: View {
    @Bindable var state: PlaygroundState
    @State private var submittedQuery = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            GlassSearchField(
                text: $state.searchText,
                prompt: "Search components",
                clearLabel: "Clear search"
            ) {
                submittedQuery = state.searchText
            }
            .frame(maxWidth: 460)

            Label(
                submittedQuery.isEmpty ? "Type a query and press Return" : "Submitted: \(submittedQuery)",
                systemImage: "magnifyingglass"
            )
            .font(.callout)
            .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

private struct ChoiceButtonSample: View {
    @Bindable var state: PlaygroundState

    private let choices = ["Automatic", "Always", "Never"]

    var body: some View {
        VStack(spacing: 18) {
            GlassChoiceButton(
                symbol: "sparkles",
                selection: $state.selectedChoice,
                options: choices,
                title: { $0 },
                section: { $0 == "Automatic" ? "Recommended" : "Custom" }
            )

            Text("Current value: \(state.selectedChoice)")
                .font(.callout)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

private struct TextFieldSample: View {
    @Bindable var state: PlaygroundState
    @State private var submittedValue = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            GlassTextField("Project name", text: $state.textFieldValue) {
                submittedValue = state.textFieldValue
            }
            .frame(maxWidth: 460)

            Text(submittedValue.isEmpty ? "Enter a value and press Return" : "Submitted: \(submittedValue)")
                .font(.callout)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

private struct RollingValuesSample: View {
    @Bindable var state: PlaygroundState

    var body: some View {
        VStack(alignment: .leading, spacing: 26) {
            VStack(alignment: .leading, spacing: 10) {
                Text("Animated value")
                    .font(.headline)
                Text(state.rollingValue, format: .number.precision(.fractionLength(1)))
                    .font(.system(size: 44, weight: .semibold, design: .rounded))
                    .rollingNumber(state.rollingValue)
            }

            RollingPercent(
                label: "Asset downloads",
                fraction: state.showsIndeterminateProgress ? nil : state.rollingValue / 100
            )
            .frame(maxWidth: 480)
        }
        .frame(maxWidth: .infinity)
    }
}
