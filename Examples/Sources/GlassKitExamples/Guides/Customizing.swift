// SPDX-License-Identifier: MIT

import GlassKit
import SwiftUI

// docs:begin customize-basic
struct CustomizableBar: View {
    static let all = ["back", "forward", "share", "tag", "trash"]
    static let symbols = [
        "back": "chevron.left", "forward": "chevron.right", "share": "square.and.arrow.up", "tag": "tag",
        "trash": "trash",
    ]

    @State private var groups = [["back", "forward"], ["share"], ["tag", "trash"]]
    /// The bar as it would be after the drop, while a drag is over it.
    @State private var preview: [[String]]?
    @State private var isEditing = false

    var body: some View {
        VStack(spacing: 16) {
            GlassLiquidBar(groups: (preview ?? groups).map { $0.map(slot) }, universe: Self.all)
                .environment(\.glassBarEditing, isEditing ? editing : nil)
            Button(isEditing ? "Done" : "Customize") { isEditing.toggle() }
                .glassButtonStyle()
        }
    }

    private var editing: GlassBarEditing {
        GlassBarEditing(
            hover: { hover in preview = hover.map { groups.moving($0) } },
            drop: { hover in groups = groups.moving(hover) })
    }

    private func slot(_ id: String) -> GlassBarSlot {
        GlassBarSlot(id: id, help: id.capitalized) { Image(systemName: Self.symbols[id] ?? "questionmark") }
    }
}

extension [[String]] {
    /// The groups after `hover` is dropped: the button joins the target's group.
    func moving(_ hover: GlassBarHover) -> [[String]] {
        var groups = map { $0.filter { $0 != hover.dragged } }
        for index in groups.indices {
            guard let place = groups[index].firstIndex(of: hover.target) else { continue }
            groups[index].insert(hover.dragged, at: hover.placement == .before ? place : place + 1)
        }
        return groups.filter { !$0.isEmpty }
    }
}
// docs:end customize-basic

// docs:begin customize-palette
struct BarPalette: View {
    let unused: [String]
    let remove: (String) -> Void

    var body: some View {
        HStack(spacing: 12) {
            ForEach(unused, id: \.self) { id in
                icon(id)
                    .glassBarDraggable(id) { GlassBarDragPreview(title: id.capitalized) { icon(id) } }
            }
        }
        .frame(maxWidth: .infinity, minHeight: 44)
        .contentShape(Rectangle())
        // A button dropped here leaves the bar.
        .dropDestination(for: String.self) { ids, _ in
            GlassBarDrag.shared.end()
            ids.forEach(remove)
            return true
        }
    }

    private func icon(_ id: String) -> some View {
        Image(systemName: CustomizableBar.symbols[id] ?? "questionmark").frame(width: 30, height: 30)
    }
}
// docs:end customize-palette

struct SpacedBar: View {
    var body: some View {
        // docs:begin customize-space
        GlassLiquidBar(
            groups: [
                [button("back", "chevron.left")],
                [.spacer(id: "space-1", width: GlassTuning.spaceWidth, help: "Space")],
                [button("search", "magnifyingglass")],
            ],
            universe: ["back", "space-1", "search"])
        // docs:end customize-space
    }

    private func button(_ id: String, _ symbol: String) -> GlassBarSlot {
        GlassBarSlot(id: id, help: id) { Image(systemName: symbol) }
    }
}

extension Example {
    static let customizing: [Example] = [
        Example("customize-basic", height: 150, duration: 7.4) {
            CustomizableBar()
        } play: { hand in
            await hand.wait(0.2)
            await hand.click("Customize")
            await hand.wait(0.2)
            await hand.drag(
                "Trash", as: "trash", over: [("Share", 0), ("Back", 8)],
                image: GlassBarDragPreview { Image(systemName: "trash") }.offset(x: -22, y: -22),
                each: { _ = GlassBarDrag.shared.begin("trash") })
            await hand.wait(0.6)
            await hand.click("Done")
            await hand.rest()
        }
    ]
}
