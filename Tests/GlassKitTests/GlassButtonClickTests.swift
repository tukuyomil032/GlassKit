// SPDX-License-Identifier: MIT

import AppKit
import SwiftUI
import Testing

@testable import GlassKit

extension GlassClickTests {
    /// Clicks buttons in a real window with mouse events, so a press gesture that
    /// keeps the click from the button fails here. Only with Liquid Glass: on
    /// macOS 15 these are SwiftUI's bordered buttons, which AppKit tracks in a loop
    /// that never sees events sent straight to the window.
    @MainActor
    @Suite(.enabled(if: GlassAppearance().usesLiquidGlass))
    struct GlassButtonClickTests {
        @Test(arguments: GlassPressStyle.allCases, [false, true])
        func clickRunsTheAction(style: GlassPressStyle, prominent: Bool) async {
            let clicks = await clicks { count in
                Button("Click", action: count)
                    .glassButtonStyle(prominent: prominent)
                    .environment(\.glassPressStyle, style)
            }
            #expect(clicks == 1)
        }

        @Test func styleOnAContainerKeepsItsButtonsSeparate() async {
            let clicks = await clicks { count in
                HStack(spacing: 0) {
                    Button("Other") {}
                    Button("Click", action: count)
                    Button("Another") {}
                }
                .glassButtonStyle()
            }
            #expect(clicks == 1)
        }

        @Test func disabledButtonIgnoresTheClick() async {
            let clicks = await clicks { count in
                Button("Click", action: count).disabled(true).glassButtonStyle()
            }
            #expect(clicks == 0)
        }

        /// A Menu takes no primitive button style: without GlassKit's menu style it
        /// would fall back to the system's look and size.
        @Test func menuKeepsTheButtonSize() {
            func size(_ content: some View) -> CGSize {
                NSHostingView(rootView: content.glassButtonStyle().menuIndicator(.hidden).fixedSize()).fittingSize
            }
            #expect(size(Menu("Click") { Button("Item") {} }) == size(Button("Click") {}))
        }

        /// Clicks the middle of `content` once and returns how often it counted.
        private func clicks<Content: View>(
            @ViewBuilder on content: (@escaping @MainActor () -> Void) -> Content
        ) async -> Int {
            let counter = GlassClickTests.Counter()
            await GlassClickTests.click(on: content { counter.value += 1 })
            return counter.value
        }
    }
}
