// SPDX-License-Identifier: MIT

import SwiftUI

/// One picture or film in docs/images: a view from the guides, and what the
/// pointer does to it.
@MainActor
struct Example {
    let name: String
    let size: CGSize
    /// Length of the film in seconds; nil for a still picture.
    let duration: Double?
    let view: AnyView
    let play: @MainActor (Hand) async -> Void

    init(
        _ name: String, width: CGFloat = 440, height: CGFloat, duration: Double? = nil,
        @ViewBuilder view: () -> some View, play: @escaping @MainActor (Hand) async -> Void = { _ in }
    ) {
        self.name = name
        size = CGSize(width: width, height: height)
        self.duration = duration
        self.view = AnyView(view())
        self.play = play
    }

    static let all: [Example] =
        start + surfaces + liquidBar + customizing + morphingBar + choosing + input + breadcrumbs + tearOff + motion
        + appearance
}
