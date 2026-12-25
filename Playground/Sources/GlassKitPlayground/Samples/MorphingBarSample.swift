// SPDX-License-Identifier: MIT

import GlassKit
import SwiftUI

/// MorphingBar changing its groups with what is selected.
struct MorphingBarSample: View {
    enum Selection: String, CaseIterable, Identifiable {
        case none, one, many, zip, busy

        var id: Self { self }
        @MainActor var title: String { text("selection.\(rawValue)") }
    }

    @State private var selection: Selection = .none
    @State private var isShowingNew = false

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            Picker(text("selection.label"), selection: $selection) {
                ForEach(Selection.allCases) { Text($0.title).tag($0) }
            }
            .pickerStyle(.segmented)
            .frame(maxWidth: 480)
            MorphingBar(groups: groups)
        }
    }

    private var groups: [GlassBarGroup] {
        let isBusy = selection == .busy
        var groups = [
            GlassBarGroup(
                id: "nav",
                items: [item("back", "chevron.left"), item("forward", "chevron.right", isEnabled: false)]),
            GlassBarGroup(
                id: "create",
                items: [
                    .init(
                        id: "new", title: text("slot.new"), symbol: "plus",
                        popover: GlassBarPopover(isPresented: $isShowingNew) {
                            Text(text("bar.newChoices")).padding(12)
                        })
                ]),
        ]
        if selection != .none {
            groups.append(
                GlassBarGroup(
                    id: "edit",
                    items: [
                        item("rename", "pencil", isEnabled: selection == .one || selection == .zip),
                        item("duplicate", "plus.square.on.square", isEnabled: !isBusy),
                        item("move", "folder.badge.plus", isEnabled: !isBusy),
                    ]))
            var archive = [item("compress", "doc.zipper", isEnabled: !isBusy)]
            if selection == .zip { archive.append(item("extract", "arrow.up.bin")) }
            groups.append(GlassBarGroup(id: "archive", items: archive))
            groups.append(GlassBarGroup(id: "trash", items: [item("trash", "trash", isEnabled: !isBusy)]))
        }
        groups.append(
            GlassBarGroup(
                id: "view", items: [item("filter", "line.3.horizontal.decrease"), item("finder", "macwindow")]))
        return groups
    }

    private func item(_ id: String, _ symbol: String, isEnabled: Bool = true) -> GlassBarItem {
        GlassBarItem(id: id, title: text("slot.\(id)"), symbol: symbol, isEnabled: isEnabled)
    }
}
