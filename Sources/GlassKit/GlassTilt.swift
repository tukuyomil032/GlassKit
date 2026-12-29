// SPDX-License-Identifier: MIT

import SwiftUI

/// How a card lies under a pointer. The turn, the light and the edge all come
/// from this one value, so they read as one sheet of glass.
struct GlassTiltPose: Equatable {
    /// The pointer from the card's center: -1 at the left or top edge, 1 at the
    /// right or bottom.
    var horizontal: Double
    var vertical: Double

    /// Flat, as without a pointer.
    static let flat = GlassTiltPose(horizontal: 0, vertical: 0)

    init(horizontal: Double, vertical: Double) {
        (self.horizontal, self.vertical) = (horizontal, vertical)
    }

    init(pointer: CGPoint, in size: CGSize) {
        func share(_ position: CGFloat, of length: CGFloat) -> Double {
            length > 0 ? min(max(position / length * 2 - 1, -1), 1) : 0
        }
        self.init(horizontal: share(pointer.x, of: size.width), vertical: share(pointer.y, of: size.height))
    }

    /// The light sits across from the pointer, on the side that comes up.
    var light: UnitPoint { UnitPoint(x: 0.5 - horizontal * 0.5, y: 0.5 - vertical * 0.5) }
    var shade: UnitPoint { UnitPoint(x: 0.5 + horizontal * 0.5, y: 0.5 + vertical * 0.5) }
}

extension EnvironmentValues {
    /// Stands in for the pointer over every `glassTilt` card inside, as a share
    /// of the card, for demos and captures. Nil follows the real pointer.
    @Entry public var glassScriptedPointer: UnitPoint?
}

/// Tilts a card so the pointer's side sinks. The pointer is read on the card's
/// flat frame: on the tilted one, the edge would flicker in and out.
private struct GlassTilt<S: InsettableShape>: ViewModifier {
    let degrees: Double
    let shape: S
    let isSelected: Bool
    @State private var pointer: CGPoint?
    @State private var size = CGSize.zero
    @Environment(\.glassScriptedPointer) private var scripted
    @Environment(\.glassAppearance) private var appearance
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        let point = scripted.map { CGPoint(x: $0.x * size.width, y: $0.y * size.height) } ?? pointer
        let isActive = point != nil
        let pose = point.map { GlassTiltPose(pointer: $0, in: size) } ?? .flat
        let isStill = appearance.reducesMotion ?? reduceMotion
        let turn = isStill ? GlassTiltPose.flat : pose
        content
            .background { surface(isLifted: isActive && !isStill) }
            .overlay { light(pose).opacity(isActive ? 1 : 0).allowsHitTesting(false) }
            .overlay {
                shape.strokeBorder(Color.accentColor, lineWidth: 2)
                    .opacity(isSelected ? 1 : 0)
                    .allowsHitTesting(false)
            }
            .rotation3DEffect(.degrees(turn.horizontal * degrees), axis: (0, 1, 0), perspective: 0.5)
            .rotation3DEffect(.degrees(-turn.vertical * degrees), axis: (1, 0, 0), perspective: 0.5)
            // Close behind the pointer, flat again soon after it leaves, no bounce.
            .animation(.easeOut(duration: (isActive ? 0.08 : 0.2) * appearance.slowdown), value: pose)
            .animation(.easeOut(duration: 0.2 * appearance.slowdown), value: isActive)
            .animation(.easeOut(duration: 0.15 * appearance.slowdown), value: isSelected)
            .contentShape(shape)
            .onGeometryChange(for: CGSize.self, of: \.size) { size = $0 }
            .onContinuousHover { phase in
                if case .active(let location) = phase { pointer = location } else { pointer = nil }
            }
    }

    /// Drawn, not Liquid Glass: the system's glass stays flat behind a turned view.
    private func surface(isLifted: Bool) -> some View {
        shape
            .fill(.background.secondary.opacity(0.82))
            .overlay(
                shape.fill(
                    LinearGradient(
                        colors: [.white.opacity(0.10), .white.opacity(0.02)], startPoint: .topLeading,
                        endPoint: .bottomTrailing))
            )
            .overlay(shape.strokeBorder(.white.opacity(0.14), lineWidth: 0.5))
            .shadow(color: .black.opacity(isLifted ? 0.28 : 0.10), radius: isLifted ? 14 : 5, y: isLifted ? 8 : 2)
    }

    /// Light on the raised side, and the glass edge catching it.
    private func light(_ pose: GlassTiltPose) -> some View {
        shape
            .fill(
                RadialGradient(
                    colors: [.white.opacity(0.16), .clear], center: pose.light, startRadius: 0,
                    endRadius: max(size.width, 1) * 0.75)
            )
            .overlay(
                shape.strokeBorder(
                    LinearGradient(
                        colors: [.white.opacity(0.75), .white.opacity(0.08)], startPoint: pose.light,
                        endPoint: pose.shade), lineWidth: 1))
    }
}

extension View {
    /// Puts the view on a card of glass that tilts toward the pointer, up to
    /// `degrees` at its edges, and catches the light on the raised side.
    /// `isSelected` draws the edge in the accent color. With Reduce Motion the
    /// card stays flat and only the light follows.
    public func glassTilt(
        degrees: Double = 4, in shape: some InsettableShape, isSelected: Bool = false
    ) -> some View {
        modifier(GlassTilt(degrees: degrees, shape: shape, isSelected: isSelected))
    }
}
