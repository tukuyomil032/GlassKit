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
                content
                    .buttonStyle(GlassPressButtonStyle(prominent: prominent))
                    .menuStyle(GlassPressMenuStyle(prominent: prominent))
            } else if prominent {
                // Small system glass buttons are rounded rectangles unless told otherwise.
                content.buttonStyle(.glassProminent).buttonBorderShape(.capsule)
            } else {
                content.buttonStyle(.glass).buttonBorderShape(.capsule)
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
///
/// A primitive style, so the press gesture goes around the whole button. Inside
/// a ButtonStyle's body, a zero-distance drag takes the click on macOS and the
/// button's action never runs.
private struct GlassPressButtonStyle: PrimitiveButtonStyle {
    let prominent: Bool

    func makeBody(configuration: Configuration) -> some View {
        GlassPressButton(configuration: configuration, prominent: prominent)
    }
}

/// The same capsule for a Menu, which takes no primitive button style.
private struct GlassPressMenuStyle: MenuStyle {
    let prominent: Bool

    func makeBody(configuration: Configuration) -> some View {
        Menu(configuration)
            .menuStyle(.button)
            .modifier(GlassPressCapsule(prominent: prominent))
    }
}

struct GlassPressButton: View {
    let configuration: PrimitiveButtonStyleConfiguration
    let prominent: Bool

    var body: some View {
        Button(configuration)
            .modifier(GlassPressCapsule(prominent: prominent))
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
}

/// Glass and the press motion around a whole button or menu.
private struct GlassPressCapsule: ViewModifier {
    let prominent: Bool
    @Environment(\.controlSize) private var controlSize
    @Environment(\.isEnabled) private var isEnabled

    func body(content: Content) -> some View {
        content
            .buttonStyle(
                GlassPressLabelStyle(prominent: prominent, padding: GlassPressButton.padding(for: controlSize))
            )
            .glassPressSurface(Capsule(), tint: prominent ? .accentColor : nil, tracksPointer: isEnabled)
            .opacity(isEnabled ? 1 : 0.45)
    }
}

/// The label alone: the glass and the press motion are drawn around the button.
private struct GlassPressLabelStyle: ButtonStyle {
    let prominent: Bool
    let padding: EdgeInsets

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(prominent ? AnyShapeStyle(.white) : AnyShapeStyle(.primary))
            .padding(padding)
            .contentShape(Capsule())
    }
}
