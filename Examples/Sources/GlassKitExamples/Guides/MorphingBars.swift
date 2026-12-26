// SPDX-License-Identifier: MIT

import GlassKit
import SwiftUI

// docs:begin morphing-basic
struct SelectionBar: View {
    @State private var hasSelection = false

    var body: some View {
        MorphingBar(groups: [
            GlassBarGroup(
                id: "main",
                items: [
                    GlassBarItem(id: "new", title: "New", symbol: "plus"),
                    GlassBarItem(id: "select", title: "Select", symbol: "checkmark.circle") { hasSelection.toggle() },
                ]),
            GlassBarGroup(
                id: "selection",
                items: hasSelection
                    ? [
                        GlassBarItem(id: "copy", title: "Copy", symbol: "doc.on.doc"),
                        GlassBarItem(id: "delete", title: "Delete", symbol: "trash"),
                    ] : []),
        ])
    }
}
// docs:end morphing-basic

// docs:begin morphing-popover
struct InfoBar: View {
    @State private var showsInfo = false

    var body: some View {
        MorphingBar(groups: [
            GlassBarGroup(
                id: "main",
                items: [
                    GlassBarItem(id: "undo", title: "Undo", symbol: "arrow.uturn.backward", isEnabled: false),
                    GlassBarItem(
                        id: "info", title: "Info", symbol: "info.circle",
                        popover: GlassBarPopover(isPresented: $showsInfo) {
                            Text("Last saved at 10:24").padding()
                        }),
                ])
        ])
    }
}
// docs:end morphing-popover

extension Example {
    static let morphingBar: [Example] = [
        Example("morphing-basic", height: 110, duration: 4.2) {
            SelectionBar()
        } play: { hand in
            await hand.wait(0.3)
            await hand.click("Select")
            await hand.wait(1.1)
            await hand.click("Select", over: 0.3)
            await hand.wait(0.5)
            await hand.rest()
        },
        Example("morphing-popover", height: 150, duration: 3.6) {
            InfoBar().padding(.bottom, 70)
        } play: { hand in
            await hand.wait(0.3)
            await hand.click("Info")
            await hand.wait(1.2)
            await hand.click("Info", over: 0.1)
            await hand.rest()
        },
    ]
}
