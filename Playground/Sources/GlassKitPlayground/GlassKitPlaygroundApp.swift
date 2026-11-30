// SPDX-License-Identifier: MIT

import SwiftUI

@main
struct GlassKitPlaygroundApp: App {
    var body: some Scene {
        WindowGroup("GlassKit Playground") {
            PlaygroundWindow()
        }
        .defaultSize(width: 1360, height: 840)
        .windowResizability(.contentSize)
    }
}
