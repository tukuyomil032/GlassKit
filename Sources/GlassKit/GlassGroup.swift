// SPDX-License-Identifier: MIT

import SwiftUI

/// Groups glass so pieces closer than `spacing` melt into each other while
/// they move. Melting is provided by `GlassEffectContainer` when Liquid Glass
/// rendering is active; material fallback rendering keeps the content grouped.
public struct GlassGroup<Content: View>: View {
    let spacing: CGFloat
    let content: Content
    @Environment(\.glassAppearance) private var appearance

    /// Pieces of glass in `content` closer than `spacing` points melt together.
    public init(spacing: CGFloat = 6, @ViewBuilder content: () -> Content) {
        self.spacing = spacing
        self.content = content()
    }

    public var body: some View {
        if appearance.usesLiquidGlass, #available(macOS 26, *) {
            GlassEffectContainer(spacing: spacing) { content }
        } else {
            content
        }
    }
}
