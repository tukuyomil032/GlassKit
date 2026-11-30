// SPDX-License-Identifier: MIT

import SwiftUI

/// Ties a piece of glass to an identity, so it morphs out of and into its
/// neighbors when Liquid Glass rendering is active. Material fallback
/// rendering moves it to its new place with matched geometry.
struct GlassIdentity: ViewModifier {
    let id: String
    let namespace: Namespace.ID
    @Environment(\.glassAppearance) private var appearance

    func body(content: Content) -> some View {
        if Self.usesLiquidGlassEffect(appearance), #available(macOS 26, *) {
            content.glassEffectID(id, in: namespace)
        } else {
            content.matchedGeometryEffect(id: id, in: namespace)
        }
    }

    static func usesLiquidGlassEffect(_ appearance: GlassAppearance) -> Bool { appearance.usesLiquidGlass }
}

extension View {
    func glassIdentity(_ id: String, in namespace: Namespace.ID) -> some View {
        modifier(GlassIdentity(id: id, namespace: namespace))
    }
}
