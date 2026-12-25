// SPDX-License-Identifier: MIT

import SwiftUI

@main
struct GlassKitPlaygroundApp: App {
    var body: some Scene {
        Window("GlassKit Playground", id: "playground") {
            PlaygroundWindow(options: PlaygroundOptions(arguments: CommandLine.arguments))
        }
        .defaultSize(width: 1080, height: 760)
    }
}
