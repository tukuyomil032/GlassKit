// SPDX-License-Identifier: MIT

import GlassKit
import SwiftUI

/// GlassKit's own glass motion next to Apple's: hold a button and drag it,
/// switch the screen to see the glass flow into a new shape, and add or
/// remove a gap to see a group tear apart and melt back.
struct GlassMotionSample: View {
    @Bindable var state: PlaygroundState

    var body: some View {
        VStack(alignment: .leading, spacing: 22) {
            VariantPicker(label: text("motion.label"), selection: $state.press)
            VariantPicker(label: text("melt.label"), selection: $state.melt)
            Button(text("autoplay"), systemImage: "play.fill") { state.autoplayRun += 1 }
                .glassButtonStyle(prominent: true)

            demo(
                text("motion.media"), switchTitle: text(state.isSearchScreen ? "motion.back" : "motion.toSearch")
            ) {
                state.isSearchScreen.toggle()
            } bar: {
                GlassLiquidBar(
                    groups: state.isSearchScreen ? searchGroups : homeGroups,
                    universe: ["opt", "back", "field", "plus", "cast", "search"]
                )
                .environment(\.glassScriptedPress, state.mediaPress)
            }

            demo(
                text("motion.files"), switchTitle: text(state.isEditorScreen ? "motion.toList" : "motion.toEditor")
            ) {
                state.isEditorScreen.toggle()
            } bar: {
                GlassLiquidBar(groups: filesGroups, universe: Self.filesUniverse)
                    .environment(\.glassScriptedPress, state.filesPress)
            }
            Toggle(text("motion.gap"), isOn: $state.splitsTrash).toggleStyle(.switch)
        }
        .task(id: state.autoplayRun) {
            guard state.autoplayRun > 0 else { return }
            for _ in 0..<state.autoplayRepeats where !Task.isCancelled {
                await GlassMotionAutoplay(state: state).run()
            }
        }
    }

    private func demo(
        _ title: String, switchTitle: String, toggle: @escaping () -> Void, @ViewBuilder bar: () -> some View
    ) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(title).font(.headline)
                Button(switchTitle, action: toggle).glassButtonStyle()
            }
            bar()
                .padding(18)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(.primary.opacity(0.08), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
    }

    // MARK: Media bar

    private var homeGroups: [[GlassBarSlot]] {
        [
            [pill("opt", "P 0pt", width: 74)],
            [pill("plus", "C 0 +", width: 74)],
            [icon("cast", "airplayvideo"), icon("search", "magnifyingglass") { state.isSearchScreen = true }],
        ]
    }

    private var searchGroups: [[GlassBarSlot]] {
        [
            [icon("back", "chevron.left") { state.isSearchScreen = false }],
            [
                GlassBarSlot(id: "field", width: 240, help: text("motion.search")) {
                    HStack(spacing: 6) {
                        Image(systemName: "magnifyingglass")
                        Text(text("motion.searchPrompt")).foregroundStyle(.secondary)
                        Spacer(minLength: 0)
                    }
                    .padding(.horizontal, 12)
                }
            ],
        ]
    }

    // MARK: Files bar

    private static let filesUniverse = [
        "back", "forward", "close", "icons", "list", "columns", "gallery", "group", "new", "save",
        "format", "rename", "duplicate", "move", "compress", "trash", "finder", "search",
    ]

    private var filesGroups: [[GlassBarSlot]] {
        if state.isEditorScreen {
            return [
                [icon("close", "chevron.left") { state.isEditorScreen = false }],
                [icon("save", "square.and.arrow.down"), icon("format", "text.alignleft")],
                [icon("search", "magnifyingglass")],
            ]
        }
        let edit = [
            icon("rename", "pencil"), icon("duplicate", "plus.square.on.square"),
            icon("move", "folder.badge.plus"), icon("compress", "doc.zipper"),
        ]
        let trash = icon("trash", "trash")
        var groups = [
            [icon("back", "chevron.left"), icon("forward", "chevron.right")],
            [
                icon("icons", "square.grid.2x2"), icon("list", "list.bullet"),
                icon("columns", "rectangle.split.3x1"), icon("gallery", "squares.below.rectangle"),
            ],
            [icon("group", "square.grid.3x1.below.line.grid.1x2")],
            [icon("new", "plus") { state.isEditorScreen = true }],
        ]
        groups += state.splitsTrash ? [edit, [trash]] : [edit + [trash]]
        groups += [[icon("finder", "macwindow")], [icon("search", "magnifyingglass")]]
        return groups
    }

    // MARK: Slots

    private func icon(_ id: String, _ symbol: String, action: @escaping () -> Void = {}) -> GlassBarSlot {
        GlassBarSlot(id: id, width: 38, help: text("slot.\(id)"), action: action) {
            Image(systemName: symbol).font(.system(size: 15, weight: .medium))
        }
    }

    private func pill(_ id: String, _ title: String, width: CGFloat) -> GlassBarSlot {
        GlassBarSlot(id: id, width: width, help: title) {
            Text(verbatim: title).font(.callout.weight(.bold))
        }
    }
}

/// Plays the sample's scenes, so they can be watched or recorded: hold, drag,
/// let go, switch screens, tear a group apart and melt it back. The waits
/// follow the Playground's speed.
@MainActor
private struct GlassMotionAutoplay {
    let state: PlaygroundState

    func run() async {
        state.isSearchScreen = false
        state.isEditorScreen = false
        state.splitsTrash = false
        await wait(0.6)

        // Hold the search button and pull it left, then open search.
        await hold(\.mediaPress, "search", to: CGSize(width: -70, height: 0))
        await wait(0.5)
        state.isSearchScreen = true
        await wait(1.0)
        // Pull the search field toward the back button: they grow a neck.
        await hold(\.mediaPress, "field", to: CGSize(width: -120, height: 0))
        await wait(0.5)
        await hold(\.mediaPress, "back", to: .zero)
        state.isSearchScreen = false
        await wait(1.0)
        // Hold a pill and drag down: it swells and follows.
        await hold(\.mediaPress, "plus", to: CGSize(width: 10, height: 30))
        await wait(0.8)

        // Tear Trash off its group and melt it back.
        state.splitsTrash = true
        await wait(1.0)
        state.splitsTrash = false
        await wait(1.0)
        await hold(\.filesPress, "trash", to: CGSize(width: 50, height: 0))
        await wait(0.6)
        state.isEditorScreen = true
        await wait(1.2)
        state.isEditorScreen = false
        await wait(1.0)
    }

    /// Presses a button, drags it to `drag` over half a second, holds, lets go.
    private func hold(
        _ press: ReferenceWritableKeyPath<PlaygroundState, GlassScriptedPress?>, _ id: String, to drag: CGSize
    ) async {
        state[keyPath: press] = GlassScriptedPress(id: id)
        await wait(0.35)
        let steps = 30
        for step in 1...steps {
            let share = CGFloat(step) / CGFloat(steps)
            state[keyPath: press] = GlassScriptedPress(
                id: id, drag: CGSize(width: drag.width * share, height: drag.height * share))
            await wait(0.5 / Double(steps))
        }
        await wait(0.4)
        state[keyPath: press] = nil
    }

    private func wait(_ seconds: Double) async {
        try? await Task.sleep(for: .seconds(seconds * state.slowdown))
    }
}
