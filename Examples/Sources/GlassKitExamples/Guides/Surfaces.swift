// SPDX-License-Identifier: MIT

import GlassKit
import SwiftUI

// docs:begin surface-basic
struct NowPlaying: View {
    var body: some View {
        HStack(spacing: 12) {
            Label("Morning Mix", systemImage: "music.note")
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .glassSurface(RoundedRectangle(cornerRadius: 14, style: .continuous))
            Label("Online", systemImage: "checkmark")
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .glassSurface(Capsule(), tint: .green.opacity(0.6))
        }
    }
}
// docs:end surface-basic

// docs:begin surface-buttons
struct ReportActions: View {
    @State private var status = "Edited"

    var body: some View {
        VStack(spacing: 14) {
            Text(status).foregroundStyle(.secondary)
            HStack(spacing: 10) {
                Button("Cancel") { status = "Cancelled" }
                Menu("Export") {
                    Button("PDF") { status = "Exported as PDF" }
                    Button("CSV") { status = "Exported as CSV" }
                }
                Button("Save") { status = "Saved" }
                    .glassButtonStyle(prominent: true)
            }
            .glassButtonStyle()
            .controlSize(.large)
        }
    }
}
// docs:end surface-buttons

// docs:begin surface-press
struct PlayButton: View {
    @State private var isPlaying = false

    var body: some View {
        Button {
            isPlaying.toggle()
        } label: {
            Image(systemName: isPlaying ? "pause.fill" : "play.fill")
                .font(.title2)
                .frame(width: 56, height: 56)
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .glassPressSurface(Circle())
        .help("Play")
    }
}
// docs:end surface-press

// docs:begin surface-group
struct MeltingPair: View {
    @State private var isApart = false

    var body: some View {
        GlassGroup(spacing: 16) {
            HStack(spacing: isApart ? 40 : 0) {
                piece("star.fill", help: "Favorite")
                piece("heart.fill", help: "Like")
            }
        }
        .animation(Motion.spring, value: isApart)
    }

    private func piece(_ symbol: String, help: String) -> some View {
        Button {
            isApart.toggle()
        } label: {
            Image(systemName: symbol).frame(width: 48, height: 48).contentShape(Circle())
        }
        .buttonStyle(.plain)
        .glassSurface(Circle())
        .help(help)
    }
}
// docs:end surface-group

struct PressGood: View {
    let open: () -> Void = {}

    var body: some View {
        // docs:begin surface-press-good
        Button("Open", action: open)
            .glassButtonStyle()
        // docs:end surface-press-good
    }
}

struct PressBad: View {
    let open: () -> Void = {}

    var body: some View {
        // docs:begin surface-press-bad
        Button("Open", action: open)
            .buttonStyle(.plain)
            .padding(.horizontal, 12)
            .padding(.vertical, 5)
            .glassSurface(Capsule())
        // docs:end surface-press-bad
    }
}

extension Example {
    static let surfaces: [Example] = [
        Example("surface-basic", height: 110) { NowPlaying() },
        Example("surface-buttons", height: 170, duration: 6.6) {
            ReportActions().padding(.bottom, 50)
        } play: { hand in
            await hand.wait(0.3)
            await hand.pull("Cancel", by: CGSize(width: -50, height: 0), hold: 0.3)
            await hand.wait(0.2)
            await hand.choose(0, inMenu: "Export", stay: 0.7)
            await hand.wait(0.2)
            await hand.click("Save")
            await hand.wait(0.4)
            await hand.rest()
        },
        Example("surface-press", height: 130, duration: 4) {
            PlayButton()
        } play: { hand in
            await hand.wait(0.3)
            await hand.click("Play")
            await hand.wait(0.4)
            await hand.pull("Play", by: CGSize(width: 70, height: 20))
            await hand.wait(0.3)
            await hand.rest()
        },
        Example("surface-group", height: 120, duration: 4) {
            MeltingPair()
        } play: { hand in
            await hand.wait(0.3)
            await hand.click("Like")
            await hand.wait(1)
            await hand.click("Like", over: 0.3)
            await hand.wait(0.5)
            await hand.rest()
        },
    ]
}
