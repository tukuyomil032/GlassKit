// SPDX-License-Identifier: MIT

import AppKit
import SwiftUI
import Testing

@testable import GlassKit

extension GlassClickTests {
    /// Every part's popover opens with AppKit's animation. Attached with its flag
    /// already true, a popover does not animate.
    @MainActor
    struct GlassPopoverHostTests {
        enum Part: CaseIterable {
            case choice, morphingBar, liquidBar
        }

        @Test(arguments: Part.allCases) func theOpeningIsAnimated(part: Part) async {
            final class Opened: @unchecked Sendable {
                var animates: [Bool] = []
            }
            let opened = Opened()
            let observer = NotificationCenter.default.addObserver(
                forName: NSPopover.willShowNotification, object: nil, queue: nil
            ) { note in
                let popover = note.object as? NSPopover
                MainActor.assumeIsolated { opened.animates.append(popover?.animates ?? false) }
            }
            defer { NotificationCenter.default.removeObserver(observer) }
            await GlassClickTests.click(on: Sample(part: part))
            #expect(opened.animates == [true])
        }

        private struct Sample: View {
            let part: Part
            @State private var isPresented = false
            @State private var choice = "One"

            private var popover: GlassBarPopover {
                GlassBarPopover(isPresented: $isPresented) { Text("Details").padding() }
            }

            var body: some View {
                switch part {
                case .choice: GlassChoiceButton(selection: $choice, options: ["One", "Two"], title: { $0 })
                case .morphingBar:
                    MorphingBar(groups: [
                        GlassBarGroup(
                            id: "bar",
                            items: [GlassBarItem(id: "info", title: "Info", symbol: "info", popover: popover)])
                    ])
                case .liquidBar:
                    GlassLiquidBar(
                        groups: [
                            [GlassBarSlot(id: "info", width: 60, help: "Info", popover: popover) { Text("Info") }]
                        ], universe: ["info"])
                }
            }
        }
    }
}
