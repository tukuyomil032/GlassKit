// SPDX-License-Identifier: MIT

import GlassKit
import SwiftUI

// docs:begin liquid-bar-basic
struct ViewSwitcher: View {
    @State private var selected = "grid"

    var body: some View {
        GlassLiquidBar(
            groups: [
                [icon("back", "chevron.left", "Back"), icon("forward", "chevron.right", "Forward")],
                [mode("grid", "square.grid.2x2", "Grid"), mode("list", "list.bullet", "List")],
            ],
            universe: ["back", "forward", "grid", "list"])
    }

    private func icon(_ id: String, _ symbol: String, _ help: String) -> GlassBarSlot {
        GlassBarSlot(
            id: id, help: help, action: { print(id) },
            label: { Image(systemName: symbol) })
    }

    private func mode(_ id: String, _ symbol: String, _ help: String) -> GlassBarSlot {
        GlassBarSlot(
            id: id, help: help, action: { selected = id },
            label: { Image(systemName: symbol).foregroundStyle(selected == id ? Color.accentColor : .primary) })
    }
}
// docs:end liquid-bar-basic

// docs:begin liquid-bar-search
struct SearchBar: View {
    @State private var isSearching = false
    @State private var query = ""
    @FocusState private var isFocused: Bool

    var body: some View {
        GlassLiquidBar(
            groups: isSearching ? [[close], [field]] : [[grid, list], [search]],
            // Every button either look can show, in the order they sit in the bar.
            universe: ["close", "grid", "list", "field", "search"])
    }

    private var search: GlassBarSlot {
        GlassBarSlot(
            id: "search", help: "Search", action: { isSearching = true },
            label: { Image(systemName: "magnifyingglass") })
    }

    private var field: GlassBarSlot {
        GlassBarSlot(id: "field", width: 220, help: "Search field") {
            TextField("Search", text: $query)
                .textFieldStyle(.plain)
                .focused($isFocused)
                .padding(.horizontal, 14)
                .onAppear { isFocused = true }
        }
    }

    private var close: GlassBarSlot {
        GlassBarSlot(
            id: "close", help: "Close search", action: { (isSearching, query) = (false, "") },
            label: { Image(systemName: "chevron.left") })
    }

    private var grid: GlassBarSlot { GlassBarSlot(id: "grid", help: "Grid") { Image(systemName: "square.grid.2x2") } }
    private var list: GlassBarSlot { GlassBarSlot(id: "list", help: "List") { Image(systemName: "list.bullet") } }
}
// docs:end liquid-bar-search

// docs:begin liquid-bar-menu
struct NewItemBar: View {
    @State private var last = "Nothing yet"
    @State private var showsInfo = false

    var body: some View {
        VStack(spacing: 14) {
            Text(last).foregroundStyle(.secondary)
            GlassLiquidBar(groups: [[new, info]], universe: ["new", "info"])
        }
    }

    private var new: GlassBarSlot {
        GlassBarSlot(
            id: "new", help: "New",
            menu: {
                Button("New File") { last = "New File" }
                Button("New Folder") { last = "New Folder" }
            },
            label: { Image(systemName: "plus") })
    }

    private var info: GlassBarSlot {
        GlassBarSlot(
            id: "info", help: "Info",
            popover: GlassBarPopover(isPresented: $showsInfo) {
                Text("12 items, 48 MB").padding()
            },
            label: { Image(systemName: "info.circle") })
    }
}
// docs:end liquid-bar-menu

// docs:begin liquid-bar-regroup
struct EditBar: View {
    @State private var isSplit = false

    var body: some View {
        GlassLiquidBar(
            groups: isSplit ? [[rename, copy], [trash]] : [[rename, copy, trash]],
            universe: ["rename", "copy", "trash"])
    }

    private var rename: GlassBarSlot {
        GlassBarSlot(id: "rename", help: "Rename") { Image(systemName: "pencil") }
    }
    private var copy: GlassBarSlot {
        GlassBarSlot(id: "copy", help: "Duplicate") { Image(systemName: "plus.square.on.square") }
    }
    private var trash: GlassBarSlot {
        GlassBarSlot(
            id: "trash", help: "Move to Trash", action: { isSplit.toggle() },
            label: { Image(systemName: "trash") })
    }
}
// docs:end liquid-bar-regroup

/// Only the custom look needs every id in `universe` to draw the glass at all.
struct UniverseGood: View {
    let back = GlassBarSlot(id: "back", help: "Back") { Image(systemName: "chevron.left") }
    let search = GlassBarSlot(id: "search", help: "Search") { Image(systemName: "magnifyingglass") }

    var body: some View {
        // docs:begin liquid-bar-universe-good
        GlassLiquidBar(groups: [[back], [search]], universe: ["back", "search"])
            .environment(\.glassMeltStyle, .custom)
        // docs:end liquid-bar-universe-good
    }
}

struct UniverseBad: View {
    let back = GlassBarSlot(id: "back", help: "Back") { Image(systemName: "chevron.left") }
    let search = GlassBarSlot(id: "search", help: "Search") { Image(systemName: "magnifyingglass") }

    var body: some View {
        // docs:begin liquid-bar-universe-bad
        GlassLiquidBar(groups: [[back], [search]], universe: ["back"])
            .environment(\.glassMeltStyle, .custom)
        // docs:end liquid-bar-universe-bad
    }
}

struct MeltStyles: View {
    @State private var isSplit = false

    var body: some View {
        HStack(spacing: 20) {
            bar.environment(\.glassMeltStyle, .custom)
            bar.environment(\.glassMeltStyle, .system)
        }
        .overlay(alignment: .bottom) {
            HStack(spacing: 20) {
                Text(verbatim: ".custom").frame(width: 180)
                Text(verbatim: ".system").frame(width: 180)
            }
            .font(.callout.monospaced()).foregroundStyle(.secondary).offset(y: 32)
        }
        .task {
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(1.4))
                isSplit.toggle()
            }
        }
    }

    private var bar: some View {
        let slots = [("a", "pencil"), ("b", "plus.square.on.square"), ("c", "trash")].map { id, symbol in
            GlassBarSlot(id: id, width: 42, help: symbol) { Image(systemName: symbol) }
        }
        return GlassLiquidBar(
            groups: isSplit ? slots.map { [$0] } : [slots], universe: ["a", "b", "c"], height: 40
        )
        .frame(width: 180)
    }
}

extension Example {
    static let liquidBar: [Example] = [
        Example("liquid-bar-basic", height: 120, duration: 6) {
            ViewSwitcher()
        } play: { hand in
            await hand.wait(0.3)
            await hand.click("List")
            await hand.wait(0.5)
            await hand.click("Grid", over: 0.35)
            await hand.wait(0.3)
            await hand.pull("Forward", by: CGSize(width: -60, height: 0))
            await hand.wait(0.3)
            await hand.rest()
        },
        Example("liquid-bar-search", height: 120, duration: 6) {
            SearchBar()
        } play: { hand in
            await hand.wait(0.3)
            await hand.click("Search")
            await hand.wait(0.7)
            await hand.type("worlds")
            await hand.wait(0.6)
            await hand.click("Close search")
            await hand.wait(0.2)
            await hand.rest()
        },
        Example("liquid-bar-menu", height: 150, duration: 6.6) {
            NewItemBar().padding(.bottom, 60)
        } play: { hand in
            await hand.wait(0.3)
            await hand.choose(1, inMenu: "New")
            await hand.wait(0.3)
            await hand.click("Info")
            await hand.wait(1.2)
            await hand.click("Info", over: 0.1)
            await hand.rest()
        },
        Example("liquid-bar-regroup", height: 120, duration: 4.6) {
            EditBar()
        } play: { hand in
            await hand.wait(0.3)
            await hand.click("Move to Trash")
            await hand.wait(1)
            await hand.click("Move to Trash", over: 0.2)
            await hand.wait(0.7)
            await hand.rest()
        },
        Example("liquid-bar-melt-styles", height: 140, duration: 5.6) { MeltStyles() },
        Example("liquid-bar-universe-good", width: 220, height: 90) { UniverseGood() },
        Example("liquid-bar-universe-bad", width: 220, height: 90) { UniverseBad() },
    ]
}
