// SPDX-License-Identifier: MIT

import SwiftUI

/// How GlassKit draws and moves, set through the environment. The defaults
/// follow the system; the UI Playground overrides them to compare looks.
public struct GlassAppearance: Sendable, Equatable {
    /// Use material-based fallback rendering, the look on macOS 15, even when
    /// Liquid Glass is available.
    public var forcesFallback = false
    /// 1 is normal speed; 4 plays every GlassKit animation at a quarter speed.
    public var slowdown: Double = 1
    /// Overrides the system's Reduce Motion when set.
    public var reducesMotion: Bool?

    /// The system's own look and speed, apart from what is passed.
    public init(forcesFallback: Bool = false, slowdown: Double = 1, reducesMotion: Bool? = nil) {
        self.forcesFallback = forcesFallback
        self.slowdown = slowdown
        self.reducesMotion = reducesMotion
    }

    /// Whether real Liquid Glass is drawn.
    public var usesLiquidGlass: Bool {
        guard !forcesFallback else { return false }
        if #available(macOS 26, *) { return true }
        return false
    }
}

extension EnvironmentValues {
    /// How the GlassKit views inside draw and move.
    @Entry public var glassAppearance = GlassAppearance()
}
