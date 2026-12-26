// SPDX-License-Identifier: MIT

import AppKit
import SwiftUI
import Testing

@testable import GlassKit

extension GlassClickTests {
    /// Clicks a bar's buttons in a real window, in every way the bar can be drawn:
    /// each has to act, and to open its menu or its popover.
    @MainActor
    struct GlassLiquidBarClickTests {
        struct Look: Sendable, CustomTestStringConvertible {
            let melt: GlassMeltStyle
            let fallback: Bool
            var testDescription: String { "\(melt.rawValue)\(fallback ? ", macOS 15 look" : "")" }
        }

        nonisolated static let looks = [
            Look(melt: .system, fallback: false), Look(melt: .system, fallback: true),
            Look(melt: .custom, fallback: false),
        ]

        @Test(arguments: looks, [true, false]) func clickActsOnce(look: Look, isEnabled: Bool) async {
            let counter = Counter()
            await click(look) {
                GlassBarSlot(id: "add", width: 60, help: "Add", isEnabled: isEnabled, action: { counter.value += 1 }) {
                    Text("Add")
                }
            }
            #expect(counter.value == (isEnabled ? 1 : 0))
        }

        @Test(arguments: looks) func clickOpensTheMenu(look: Look) async {
            let counter = Counter()
            let observer = NotificationCenter.default.addObserver(
                forName: NSMenu.didBeginTrackingNotification, object: nil, queue: nil
            ) { note in
                nonisolated(unsafe) let menu = note.object as? NSMenu
                MainActor.assumeIsolated {
                    counter.value += 1
                    GlassClickTests.openMenu = menu
                }
            }
            defer {
                NotificationCenter.default.removeObserver(observer)
                GlassClickTests.openMenu = nil
            }
            await click(look) {
                GlassBarSlot(id: "more", width: 60, help: "More", menu: { Button("Item") {} }, label: { Text("More") })
            }
            #expect(counter.value == 1)
        }

        @Test(arguments: looks) func clickOpensThePopover(look: Look) async {
            let counter = Counter()
            await click(look) { isPresented in
                GlassBarSlot(
                    id: "info", width: 60, help: "Info",
                    popover: GlassBarPopover(isPresented: isPresented) {
                        Text("Details").padding().onAppear { counter.value += 1 }
                    },
                    label: { Text("Info") })
            }
            #expect(counter.value == 1)
        }

        /// A search field is a button's label; the click has to reach it.
        @Test(arguments: looks) func clickReachesATextField(look: Look) async {
            let typed = Typed()
            await click(look, typing: "world") {
                GlassBarSlot(id: "search", width: 160, help: "Search") {
                    TextField("Search", text: Binding(get: { typed.text }, set: { typed.text = $0 }))
                        .textFieldStyle(.plain).padding(.horizontal, 12)
                }
            }
            #expect(typed.text == "world")
        }

        @MainActor @Observable final class Typed {
            var text = ""
        }

        private func click(_ look: Look, typing text: String, slot: @escaping () -> GlassBarSlot) async {
            await click(look, typing: text) { _ in slot() }
        }

        private func click(_ look: Look, slot: @escaping () -> GlassBarSlot) async {
            await click(look) { _ in slot() }
        }

        private func click(
            _ look: Look, typing text: String? = nil, slot: @escaping (Binding<Bool>) -> GlassBarSlot
        ) async {
            await GlassClickTests.click(
                typing: text,
                on: Bar(slot: slot)
                    .environment(\.glassMeltStyle, look.melt)
                    .environment(\.glassAppearance, GlassAppearance(forcesFallback: look.fallback)))
        }

        private struct Bar: View {
            let slot: (Binding<Bool>) -> GlassBarSlot
            @State private var isPresented = false

            var body: some View {
                let slot = slot($isPresented)
                GlassLiquidBar(groups: [[slot]], universe: [slot.id])
            }
        }
    }
}
