// SPDX-License-Identifier: MIT

import GlassKit
import SwiftUI

private struct MockFile: Identifiable {
    let id: String
    let title: String
    let detail: String
    let symbol: String
    let tint: Color
}

struct FileBrowserMockup: View {
    @Bindable var state: PlaygroundState

    private let layoutOptions = ["Icons", "List"]
    private let sortOptions = ["Name", "Date Modified", "Kind"]
    private let sidebarRows = [
        MockupSidebarRow(title: "Recents", symbol: "clock"),
        MockupSidebarRow(title: "Applications", symbol: "square.grid.2x2"),
        MockupSidebarRow(title: "Documents", symbol: "doc.text"),
        MockupSidebarRow(title: "Downloads", symbol: "arrow.down.circle"),
    ]
    private let files = [
        MockFile(id: "glasskit", title: "GlassKit", detail: "Swift Package", symbol: "drop.fill", tint: .cyan),
        MockFile(id: "playground", title: "Playground", detail: "Folder", symbol: "folder.fill", tint: .blue),
        MockFile(id: "readme", title: "README.md", detail: "Markdown", symbol: "doc.text.fill", tint: .purple),
        MockFile(id: "assets", title: "Assets", detail: "Folder", symbol: "folder.fill", tint: .orange),
        MockFile(id: "examples", title: "Examples", detail: "Folder", symbol: "folder.fill", tint: .yellow),
        MockFile(id: "package", title: "Package.swift", detail: "Swift Source", symbol: "swift", tint: .red),
    ]

    private var visibleFiles: [MockFile] {
        let query = state.searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        let results = files.filter {
            query.isEmpty || "\($0.title) \($0.detail)".localizedCaseInsensitiveContains(query)
        }
        switch state.selectedFileSort {
        case "Kind": return results.sorted { $0.detail < $1.detail }
        case "Date Modified": return Array(results.reversed())
        default: return results.sorted { $0.title.localizedStandardCompare($1.title) == .orderedAscending }
        }
    }

    private var navigationSlots: [GlassBarSlot] {
        [
            GlassBarSlot(id: "back", help: "Back") { Image(systemName: "chevron.left") },
            GlassBarSlot(id: "forward", help: "Forward") { Image(systemName: "chevron.right") },
        ]
    }

    private var actionSlots: [GlassBarSlot] {
        [
            GlassBarSlot(id: "view", help: "Change view") { Image(systemName: "square.grid.2x2") },
            GlassBarSlot(id: "new", help: "New folder") { Image(systemName: "folder.badge.plus") },
            GlassBarSlot(id: "more", help: "More actions") { Image(systemName: "ellipsis") },
        ]
    }

    private var groups: [[GlassBarSlot]] {
        var result = [[GlassBarSlot]]()
        if state.showsNavigationSlots { result.append(navigationSlots) }
        if state.showsActionSlots { result.append(actionSlots) }
        return result
    }

    var body: some View {
        MockupWindow(title: "Files") {
            VStack(spacing: 0) {
                HStack(spacing: 16) {
                    GlassLiquidBar(
                        groups: groups,
                        universe: ["back", "forward", "view", "new", "more"],
                        height: 38
                    )

                    GlassSearchField(text: $state.searchText, prompt: "Search Files", clearLabel: "Clear search")
                        .frame(maxWidth: 360)
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 12)

                Divider()

                HStack(spacing: 0) {
                    MockupSidebar(rows: sidebarRows, selection: state.selectedFileLocation) { location in
                        state.selectedFileLocation = location
                    }
                    Divider()

                    VStack(alignment: .leading, spacing: 18) {
                        HStack(alignment: .firstTextBaseline) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(state.selectedFileLocation)
                                    .font(.title2.weight(.semibold))
                                Text(locationDescription)
                                    .font(.callout)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer(minLength: 8)
                            Text("\(visibleFiles.count) items")
                                .font(.callout.monospacedDigit())
                                .foregroundStyle(.secondary)
                        }

                        HStack(spacing: 12) {
                            GlassSegmentedPicker(
                                layoutOptions,
                                selection: $state.selectedFileLayout,
                                title: { $0 },
                                symbol: { layoutSymbol($0) }
                            )
                            .frame(maxWidth: 380)

                            Spacer(minLength: 4)

                            GlassChoiceButton(
                                symbol: "arrow.up.arrow.down",
                                selection: $state.selectedFileSort,
                                options: sortOptions,
                                title: { $0 },
                                section: { _ in "Sort By" }
                            )
                        }

                        if state.selectedFileLayout == "List" {
                            fileList
                        } else {
                            LazyVGrid(
                                columns: [GridItem(.adaptive(minimum: 118), spacing: 12)],
                                spacing: 12
                            ) {
                                ForEach(visibleFiles) { file in
                                    fileTile(file)
                                }
                            }
                        }

                        Spacer(minLength: 0)

                        HStack {
                            Label("iCloud Drive", systemImage: "icloud.fill")
                            Spacer()
                            Text("Synced")
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundStyle(.green)
                        }
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    }
                    .padding(22)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                }
            }
        }
    }

    @ViewBuilder
    private var fileList: some View {
        VStack(spacing: 4) {
            ForEach(visibleFiles) { file in
                Button {
                    state.selectedFileID = file.id
                } label: {
                    HStack(spacing: 12) {
                        Image(systemName: file.symbol)
                            .foregroundStyle(file.tint)
                            .frame(width: 24)
                        Text(file.title)
                        Spacer()
                        Text(file.detail)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 8)
                    .background {
                        if state.selectedFileID == file.id {
                            Capsule().fill(.tint.opacity(0.16))
                        }
                    }
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func fileTile(_ file: MockFile) -> some View {
        Button {
            state.selectedFileID = file.id
        } label: {
            VStack(spacing: 10) {
                Image(systemName: file.symbol)
                    .font(.system(size: 28, weight: .medium))
                    .foregroundStyle(file.tint)
                    .frame(width: 64, height: 64)
                    .glassSurface(
                        state.surfaceShape.shape,
                        interactive: state.surfaceIsInteractive,
                        tint: state.selectedFileID == file.id ? state.surfaceTint.color : nil
                    )

                VStack(spacing: 3) {
                    Text(file.title)
                        .font(.callout.weight(.medium))
                        .lineLimit(1)
                    Text(file.detail)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }
            .frame(maxWidth: .infinity, minHeight: 126)
            .contentShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .background {
                if state.selectedFileID == file.id {
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(.tint.opacity(0.1))
                }
            }
        }
        .buttonStyle(.plain)
    }

    private func layoutSymbol(_ layout: String) -> String {
        switch layout {
        case "List": "list.bullet"
        default: "square.grid.2x2"
        }
    }

    private var locationDescription: String {
        switch state.selectedFileLocation {
        case "Recents": "Items you opened recently"
        case "Applications": "Apps installed on this Mac"
        case "Downloads": "Files downloaded from the web"
        default: "Synced with iCloud Drive"
        }
    }
}
