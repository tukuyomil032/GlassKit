// SPDX-License-Identifier: MIT

import GlassKit
import SwiftUI

// docs:begin look-fallback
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
// docs:end look-fallback

// docs:begin look-slow
struct SlowBar: View {
    var body: some View {
        EditBar()
            .environment(\.glassAppearance, GlassAppearance(slowdown: 4))
    }
}
// docs:end look-slow

// docs:begin look-press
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
// docs:end look-press

// docs:begin look-own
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
// docs:end look-own

// docs:begin look-haptics
struct SettingsAwareBar<Content: View>: View {
    @AppStorage("haptics") private var haptics = false
    @ViewBuilder let content: Content

    var body: some View {
        content.environment(\.glassHaptics, haptics)
    }
}
// docs:end look-haptics

extension Example {
    static let appearance: [Example] = [
        Example("look-fallback", height: 130) { FallbackPreview() },
        Example("look-slow", height: 110, duration: 5.6) {
            SlowBar()
        } play: { hand in
            await hand.wait(0.3)
            await hand.click("Move to Trash")
            await hand.wait(1.8)
            await hand.click("Move to Trash", over: 0.2)
            await hand.wait(1.6)
            await hand.rest()
        },
        Example("look-press", height: 110, duration: 4.6) {
            PressStyles()
        } play: { hand in
            await hand.wait(0.3)
            await hand.pull("Spring", by: CGSize(width: -60, height: 0))
            await hand.wait(0.2)
            await hand.pull("System", by: CGSize(width: 60, height: 0))
            await hand.wait(0.2)
            await hand.rest()
        },
    ]
}
