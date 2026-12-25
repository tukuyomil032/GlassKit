// SPDX-License-Identifier: MIT

import GlassKit
import SwiftUI

/// GlassBreadcrumbBar over a few folders and files: open folders to see crumbs
/// push in, click a crumb to see them drawn back, drag a file onto a crumb or
/// a folder to see it swell or dent.
struct BreadcrumbSample: View {
    @Bindable var state: PlaygroundState
    @State private var folder = ["Documents"]
    @State private var dents = true
    @State private var targetedTile: String?
    @State private var moved: (items: String, target: String)?

    private static let root = "Home"
    private static let tiles: [(name: String, isFolder: Bool)] = [
        ("Projects", true), ("Pictures", true), ("Archive", true), ("Notes.txt", false),
        ("Budget.csv", false), ("Banner.png", false),
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            VariantPicker(label: text("crumbLook.label"), selection: $state.crumbLook)
            Toggle(text("crumbs.dent"), isOn: $dents)
            HStack(spacing: 10) {
                Button(text("crumbs.deeper"), systemImage: "arrow.down.right") {
                    folder += ["Projects", "Website", "Images"]
                }
                .glassButtonStyle()
                Button(text("crumbs.top"), systemImage: "arrow.up.left") { folder = [] }
                    .glassButtonStyle()
                Button(text("autoplay"), systemImage: "play.fill") { state.autoplayRun += 1 }
                    .glassButtonStyle()
            }
            VStack(spacing: 0) {
                tileGrid
                crumbs
            }
            .frame(maxWidth: 560)
            .background(.background, in: RoundedRectangle(cornerRadius: 10))
            .clipShape(RoundedRectangle(cornerRadius: 10))
            Text(moved.map { text("crumbs.moved", $0.items, $0.target) } ?? " ")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .task(id: state.autoplayRun) {
            guard state.autoplayRun > 0 else { return }
            for step in 0..<(state.autoplayRepeats * 4) where !Task.isCancelled {
                try? await Task.sleep(for: .seconds(1.3 * state.slowdown))
                switch step % 4 {
                case 0: folder += ["Projects", "Website"]
                case 1: folder += ["Images"]
                case 2: folder = Array(folder.prefix(1))
                default: folder = ["Documents"]
                }
            }
        }
    }

    private var crumbs: some View {
        GlassBreadcrumbBar(
            path: [Self.root] + folder, look: state.crumbLook.look,
            open: { folder = Array(folder.prefix($0)) },
            drop: { depth, items in
                moved = (items.joined(separator: ", "), ([Self.root] + folder)[depth])
                return true
            },
            label: { depth, title in
                Label(title, systemImage: depth == 0 ? "house.fill" : "folder.fill")
            }
        )
        .font(.callout)
        .padding(.horizontal, 12)
        .frame(height: 32)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.bar)
        .overlay(alignment: .top) { Divider() }
    }

    private var tileGrid: some View {
        HStack(alignment: .top, spacing: 14) {
            ForEach(Self.tiles, id: \.name) { tile in
                VStack(spacing: 4) {
                    Image(systemName: tile.isFolder ? "folder.fill" : "doc.fill")
                        .font(.system(size: 34))
                        .foregroundStyle(tile.isFolder ? Color.accentColor : .secondary)
                    Text(verbatim: tile.name).font(.caption).lineLimit(1).truncationMode(.middle)
                }
                .frame(width: 72)
                .glassDropDent(isTargeted: dents && targetedTile == tile.name)
                .onTapGesture(count: 2) { if tile.isFolder { folder.append(tile.name) } }
                .draggable(tile.name)
                .dropDestination(for: String.self) { items, _ in
                    guard tile.isFolder else { return false }
                    moved = (items.joined(separator: ", "), tile.name)
                    return true
                } isTargeted: { over in
                    if over, tile.isFolder {
                        targetedTile = tile.name
                    } else if targetedTile == tile.name {
                        targetedTile = nil
                    }
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
