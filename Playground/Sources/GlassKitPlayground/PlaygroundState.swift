// SPDX-License-Identifier: MIT

import GlassKit
import Observation
import SwiftUI

/// The look and speed every part shares, and what the longer samples show.
/// Kept while switching parts.
@MainActor
@Observable
final class PlaygroundState {
    var part: PlaygroundPart = .glassMotion

    var isDark = true
    var reducesMotion = false
    var forcesFallback = false
    var slowdown: Double = 1

    var press: PressVariant = .spring
    var melt: MeltVariant = .apple
    var crumbLook: CrumbLookVariant = .glass

    // MARK: Glass Motion

    var isSearchScreen = false
    var isEditorScreen = false
    var splitsTrash = false
    /// Presses played by the autoplay.
    var mediaPress: GlassScriptedPress?
    var filesPress: GlassScriptedPress?

    // MARK: Autoplay

    /// Bumped to (re)start the autoplay of the part on screen.
    var autoplayRun = 0
    var autoplayRepeats = 1

    var appearance: GlassAppearance {
        GlassAppearance(forcesFallback: forcesFallback, slowdown: slowdown, reducesMotion: reducesMotion)
    }

    init(options: PlaygroundOptions = PlaygroundOptions()) {
        if let part = options.part { self.part = part }
        isDark = !options.isLight
        forcesFallback = options.forcesFallback
        if options.autoplayRepeats > 0 {
            autoplayRepeats = options.autoplayRepeats
            autoplayRun = 1
        }
    }
}
