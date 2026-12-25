// SPDX-License-Identifier: MIT

import SwiftUI

extension View {
    /// Glass buttons with GlassKit's press motion while Liquid Glass rendering
    /// is active. They swell, glow and stretch while held, like iOS. Fallback
    /// rendering (macOS 15, or when forced) uses bordered button styles.
    /// With `glassPressStyle` set to `.system`, SwiftUI's own `.glass` styles.
    public func glassButtonStyle(prominent: Bool = false) -> some View {
        modifier(GlassButtonStyleModifier(prominent: prominent))
    }
}

private struct GlassButtonStyleModifier: ViewModifier {
    let prominent: Bool
    @Environment(\.glassAppearance) private var appearance
    @Environment(\.glassPressStyle) private var pressStyle

    func body(content: Content) -> some View {
        if appearance.usesLiquidGlass, #available(macOS 26, *) {
            if pressStyle != .system {
                content.buttonStyle(GlassPressButtonStyle(prominent: prominent))
            } else if prominent {
                content.buttonStyle(.glassProminent)
            } else {
                content.buttonStyle(.glass)
            }
        } else if prominent {
            content.buttonStyle(.borderedProminent)
        } else {
            content.buttonStyle(.bordered)
        }
    }
}

/// A glass capsule button drawn by GlassKit, so it can take the press motion.
/// Sized like SwiftUI's `.glass` buttons for each control size.
private struct GlassPressButtonStyle: ButtonStyle {
    let prominent: Bool

    func makeBody(configuration: Configuration) -> some View {
        GlassPressButton(configuration: configuration, prominent: prominent)
    }
}

struct GlassPressButton: View {
    let configuration: ButtonStyleConfiguration
    let prominent: Bool
    @Environment(\.controlSize) private var controlSize
    @Environment(\.isEnabled) private var isEnabled

    private var padding: EdgeInsets {
        Self.padding(for: controlSize)
    }

    static func padding(for controlSize: ControlSize) -> EdgeInsets {
        switch controlSize {
        case .mini: EdgeInsets(top: 2, leading: 7, bottom: 2, trailing: 7)
        case .small: EdgeInsets(top: 3, leading: 9, bottom: 3, trailing: 9)
        case .large: EdgeInsets(top: 7, leading: 14, bottom: 7, trailing: 14)
        case .extraLarge: EdgeInsets(top: 9, leading: 18, bottom: 9, trailing: 18)
        default: EdgeInsets(top: 5, leading: 12, bottom: 5, trailing: 12)
        }
    }

    var body: some View {
        configuration.label
            .foregroundStyle(prominent ? AnyShapeStyle(.white) : AnyShapeStyle(.primary))
            .padding(padding)
            .contentShape(Capsule())
            .glassPressSurface(Capsule(), tint: prominent ? .accentColor : nil, tracksPointer: isEnabled)
            .opacity(isEnabled ? 1 : 0.45)
    }
}
