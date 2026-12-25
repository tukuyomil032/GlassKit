// SPDX-License-Identifier: MIT

import GlassKit
import SwiftUI

/// A command line with "jump to latest" tearing off its glass (GlassTearOff),
/// over a log, to compare Apple's melting with GlassKit's.
struct TearOffSample: View {
    @Bindable var state: PlaygroundState
    @State private var isTorn = false
    @State private var command = ""
    @FocusState private var isFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            VariantPicker(label: text("melt.label"), selection: $state.melt)
            HStack(spacing: 10) {
                Button(
                    text(isTorn ? "tearOff.melt" : "tearOff.tear"),
                    systemImage: isTorn ? "arrow.down.to.line" : "arrow.up"
                ) { isTorn.toggle() }
                .glassButtonStyle()
                Button(text("autoplay"), systemImage: "play.fill") { state.autoplayRun += 1 }
                    .glassButtonStyle()
            }
            VStack(spacing: 0) {
                log
                Divider()
                GlassTearOff(isTorn: isTorn, isSwollen: isFocused) {
                    commandLine
                } piece: {
                    latest
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
            }
            .frame(maxWidth: 560)
            .background(.background, in: RoundedRectangle(cornerRadius: 10))
        }
        .task(id: state.autoplayRun) {
            guard state.autoplayRun > 0 else { return }
            for _ in 0..<(state.autoplayRepeats * 2) where !Task.isCancelled {
                try? await Task.sleep(for: .seconds(1.4 * state.slowdown))
                isTorn.toggle()
            }
        }
    }

    private var commandLine: some View {
        HStack(spacing: 8) {
            Text(verbatim: ">").font(.system(.body, design: .monospaced)).foregroundStyle(.secondary)
            TextField(text("tearOff.command"), text: $command)
                .textFieldStyle(.plain)
                .font(.system(.body, design: .monospaced))
                .focused($isFocused)
            Button(text("tearOff.send")) { command = "" }
                .glassButtonStyle(prominent: true)
        }
        .padding(.leading, 14)
        .padding(.trailing, 4)
        .padding(.vertical, 4)
    }

    private var latest: some View {
        Button {
            isTorn = false
        } label: {
            Image(systemName: "arrow.down.to.line")
                .font(.system(size: 14, weight: .semibold))
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .help(text("tearOff.latest"))
        .accessibilityLabel(text("tearOff.latest"))
    }

    /// A few log lines behind the floating piece.
    private var log: some View {
        VStack(alignment: .leading, spacing: 2) {
            ForEach(1..<10, id: \.self) { line in
                Text(verbatim: "[12:0\(line):14] build: step \(line) of 9 finished")
                    .font(.system(.callout, design: .monospaced))
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
    }
}
