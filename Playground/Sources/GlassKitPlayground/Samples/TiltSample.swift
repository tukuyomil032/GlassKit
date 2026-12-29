// SPDX-License-Identifier: MIT

import GlassKit
import SwiftUI

/// Cards that tilt under the pointer; a click selects one.
struct TiltSample: View {
    let state: PlaygroundState
    @State private var selected = "design"
    @State private var pointer: UnitPoint?

    private static let cards = ["design", "photo", "productivity"]

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack(spacing: 14) {
                Text(text("tilt.hint")).foregroundStyle(.secondary)
                Button(text("autoplay"), systemImage: "play.fill") { state.autoplayRun += 1 }
                    .glassButtonStyle()
            }
            HStack(spacing: 18) {
                ForEach(Self.cards, id: \.self) { card in
                    VStack(alignment: .leading, spacing: 12) {
                        Text(text("category.\(card)")).font(.headline)
                        Text(text("tilt.detail")).font(.callout).foregroundStyle(.secondary)
                        Button(text("buttons.install"), systemImage: "arrow.down") {}
                            .glassButtonStyle(prominent: true)
                            .controlSize(.small)
                    }
                    .padding(16)
                    .frame(width: 210, alignment: .leading)
                    .glassTilt(
                        in: RoundedRectangle(cornerRadius: 14, style: .continuous), isSelected: selected == card
                    )
                    .onTapGesture { selected = card }
                }
            }
            .environment(\.glassScriptedPointer, pointer)
        }
        .task(id: state.autoplayRun) {
            guard state.autoplayRun > 0 else { return }
            // Once around the cards' edges, then off them.
            for step in 0...(180 * state.autoplayRepeats) where !Task.isCancelled {
                let angle = Double(step) / 180 * 2 * .pi
                pointer = UnitPoint(x: 0.5 + cos(angle) * 0.46, y: 0.5 + sin(angle) * 0.46)
                try? await Task.sleep(for: .milliseconds(16))
            }
            pointer = nil
        }
    }
}

/// Text that blurs through a change, for a moment and with a hold.
struct BlurSample: View {
    let state: PlaygroundState
    @State private var isNight = false

    var body: some View {
        VStack(alignment: .leading, spacing: 22) {
            Button(text("blur.change")) { isNight.toggle() }.glassButtonStyle(prominent: true)
            row(text("blur.short")).glassBlurPulse(isNight)
            row(text("blur.held")).glassBlurPulse(isNight, hold: 0.48)
        }
        .task(id: state.autoplayRun) {
            guard state.autoplayRun > 0 else { return }
            for _ in 0..<(2 * state.autoplayRepeats) where !Task.isCancelled {
                try? await Task.sleep(for: .seconds(1.2 * state.slowdown))
                isNight.toggle()
            }
        }
    }

    private func row(_ title: String) -> some View {
        Label(title, systemImage: isNight ? "moon.stars.fill" : "sun.max.fill")
            .font(.title.weight(.semibold))
    }
}
