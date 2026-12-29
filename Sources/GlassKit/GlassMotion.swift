// SPDX-License-Identifier: MIT

import SwiftUI

/// The springs GlassKit moves with, resolved against Reduce Motion and the
/// appearance's slowdown. Nil means "no animation".
struct GlassMotion {
    let appearance: GlassAppearance
    let systemReducesMotion: Bool

    private var reduces: Bool { appearance.reducesMotion ?? systemReducesMotion }
    static func scaled(_ duration: Double, slowdown: Double) -> Double { duration * slowdown }

    /// Pieces of glass appearing, leaving and changing shape.
    var morph: Animation? {
        reduces
            ? nil
            : .spring(response: Self.scaled(0.42, slowdown: appearance.slowdown), dampingFraction: 0.78)
    }

    /// A selection sliding between segments.
    var slide: Animation? {
        reduces
            ? nil
            : .spring(response: Self.scaled(0.34, slowdown: appearance.slowdown), dampingFraction: 0.82)
    }

    /// Glass swelling under a press and following the pointer: quick and firm.
    var press: Animation? {
        reduces
            ? nil
            : .spring(response: Self.scaled(0.2, slowdown: appearance.slowdown), dampingFraction: 0.72)
    }

    /// Letting go: loose enough to dip below rest size once before settling,
    /// like iOS glass does.
    var release: Animation? {
        reduces
            ? nil
            : .spring(response: Self.scaled(0.38, slowdown: appearance.slowdown), dampingFraction: 0.48)
    }

    /// Groups melting together, tearing apart and trading places; a little
    /// overshoot so they settle a few points past and come back.
    var liquid: Animation? {
        reduces
            ? nil
            : .spring(response: Self.scaled(0.36, slowdown: appearance.slowdown), dampingFraction: 0.68)
    }

    /// Small state changes such as a focus ring or a chevron turning.
    var quick: Animation? {
        reduces ? nil : .easeOut(duration: Self.scaled(0.15, slowdown: appearance.slowdown))
    }
}

/// Blurs a piece of glass while it changes shape (see AnyTransition.glassBlur).
private struct GlassBlur: ViewModifier {
    let radius: CGFloat

    func body(content: Content) -> some View {
        content.blur(radius: radius)
    }
}

extension AnyTransition {
    /// Glass coming in or going out blurs through the change, as iOS glass
    /// does while it flows into a new shape. Combine it with a move or scale.
    public static var glassBlur: AnyTransition {
        .modifier(active: GlassBlur(radius: GlassTuning.morphBlur), identity: GlassBlur(radius: 0))
    }
}

/// Blurs the view through a change and lets it clear (0.09 s up and 0.16 s
/// down, as iOS glass does while it flows into a new shape). Nothing under
/// Reduce Motion.
private struct GlassBlurPulse<Trigger: Equatable & Sendable>: ViewModifier {
    let trigger: Trigger
    let hold: Double
    let radius: CGFloat
    @Environment(\.glassAppearance) private var appearance
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        let motion = GlassMotion(appearance: appearance, systemReducesMotion: reduceMotion)
        let timing = GlassBlurPulseTiming(slowdown: appearance.slowdown, hold: hold, radius: radius)
        if motion.morph == nil {
            content
        } else if hold > 0 {
            content.modifier(GlassHeldBlur(trigger: trigger, timing: timing))
        } else {
            content.keyframeAnimator(initialValue: CGFloat(0), trigger: trigger) { content, blur in
                content.blur(radius: blur)
            } keyframes: { _ in
                CubicKeyframe(timing.peakBlur, duration: timing.riseDuration)
                CubicKeyframe(0, duration: timing.clearDuration)
            }
        }
    }
}

/// The pulse with a hold. Not keyframes: those start again from sharp, and a
/// second change during the hold has to keep the blur up instead.
private struct GlassHeldBlur<Trigger: Equatable>: ViewModifier {
    let trigger: Trigger
    let timing: GlassBlurPulseTiming
    @State private var radius: CGFloat = 0
    @State private var clearing: Task<Void, Never>?

    func body(content: Content) -> some View {
        content
            .blur(radius: radius)
            .onChange(of: trigger) {
                clearing?.cancel()
                withAnimation(.easeOut(duration: timing.riseDuration)) { radius = timing.peakBlur }
                clearing = Task {
                    try? await Task.sleep(for: .seconds(timing.riseDuration + timing.holdDuration))
                    guard !Task.isCancelled else { return }
                    withAnimation(.easeOut(duration: timing.clearDuration)) { radius = 0 }
                }
            }
    }
}

struct GlassBlurPulseTiming: Equatable {
    let peakBlur: CGFloat
    let riseDuration: Double
    let holdDuration: Double
    let clearDuration: Double

    init(slowdown: Double, hold: Double = 0, radius: CGFloat = GlassTuning.morphBlur) {
        peakBlur = radius
        riseDuration = GlassMotion.scaled(0.09, slowdown: slowdown)
        holdDuration = GlassMotion.scaled(hold, slowdown: slowdown)
        clearDuration = GlassMotion.scaled(0.16, slowdown: slowdown)
    }
}

extension View {
    /// Blurs this view through a change whenever `trigger` changes: for a
    /// quarter of a second, plus `hold` seconds at the full `radius`. A change
    /// during the hold makes it start over, without clearing in between.
    public func glassBlurPulse(
        _ trigger: some Equatable & Sendable, hold: Double = 0, radius: CGFloat = GlassTuning.morphBlur
    ) -> some View {
        modifier(GlassBlurPulse(trigger: trigger, hold: hold, radius: radius))
    }
}

/// Reads the environment GlassMotion needs.
struct GlassMotionReader<Content: View>: View {
    @Environment(\.glassAppearance) private var appearance
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @ViewBuilder var content: (GlassMotion) -> Content

    var body: some View {
        content(GlassMotion(appearance: appearance, systemReducesMotion: reduceMotion))
    }
}
