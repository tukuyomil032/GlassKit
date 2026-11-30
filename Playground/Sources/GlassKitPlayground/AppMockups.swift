// SPDX-License-Identifier: MIT

import GlassKit
import SwiftUI

struct AppMockupPreview: View {
    @Bindable var state: PlaygroundState
    let page: PlaygroundPage

    @ViewBuilder
    var body: some View {
        switch page {
        case .pluginLibrary:
            PluginLibraryMockup(state: state)
        case .fileBrowser:
            FileBrowserMockup(state: state)
        case .documentEditor:
            DocumentEditorMockup(state: state)
        default:
            EmptyView()
        }
    }
}

struct MockupWindow<Content: View>: View {
    let title: String
    @ViewBuilder var content: Content

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                HStack(spacing: 8) {
                    Circle().fill(.red.gradient)
                    Circle().fill(.yellow.gradient)
                    Circle().fill(.green.gradient)
                }
                .frame(width: 54, height: 12)

                Spacer()
                Text(title)
                    .font(.headline)
                Spacer()

                Image(systemName: "ellipsis")
                    .foregroundStyle(.secondary)
                    .frame(width: 36, height: 28)
            }
            .padding(.horizontal, 16)
            .frame(height: 46)
            .background(.bar)

            Divider()

            content
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(.white.opacity(0.14), lineWidth: 1)
        }
        .shadow(color: .black.opacity(0.22), radius: 28, y: 14)
        .frame(minHeight: 520)
    }
}

struct MockupSidebarRow: Identifiable {
    let title: String
    let symbol: String

    var id: String { title }
}

struct MockupSidebar: View {
    let rows: [MockupSidebarRow]
    let selection: String
    let select: (String) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            ForEach(rows) { row in
                Button {
                    select(row.title)
                } label: {
                    Label(row.title, systemImage: row.symbol)
                        .lineLimit(1)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 8)
                        .background {
                            if selection == row.title {
                                RoundedRectangle(cornerRadius: 8, style: .continuous)
                                    .fill(.tint.opacity(0.16))
                            }
                        }
                        .contentShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                }
                .buttonStyle(.plain)
                .foregroundStyle(selection == row.title ? .primary : .secondary)
            }
            Spacer(minLength: 0)
        }
        .font(.callout)
        .padding(12)
        .frame(width: 164, alignment: .leading)
        .background(.bar.opacity(0.48))
    }
}

private struct PluginPackage: Identifiable {
    let id: String
    let title: String
    let detail: String
    let symbol: String
    let category: String
    let downloads: String
    let hasUpdate: Bool
}

private struct PluginLibraryMockup: View {
    @Bindable var state: PlaygroundState

    private let tabs = ["Discover", "Installed", "Updates"]
    private let sortOptions = ["Relevance", "Recently Added", "Name"]
    private let categories = ["All Categories", "Interface", "Data", "Developer Tools", "Testing"]
    private let sidebarRows = [
        MockupSidebarRow(title: "Discover", symbol: "sparkle.magnifyingglass"),
        MockupSidebarRow(title: "Installed", symbol: "checkmark.circle"),
        MockupSidebarRow(title: "Updates", symbol: "arrow.down.circle"),
    ]
    private let packages = [
        PluginPackage(
            id: "glasskit", title: "GlassKit", detail: "Liquid Glass controls for SwiftUI", symbol: "drop.fill",
            category: "Interface", downloads: "12.6k", hasUpdate: true),
        PluginPackage(
            id: "swift-collections", title: "Swift Collections", detail: "Ordered and persistent collections",
            symbol: "square.stack.3d.up.fill", category: "Data", downloads: "8.4m", hasUpdate: false),
        PluginPackage(
            id: "swift-format", title: "Swift Format", detail: "Formatting for Swift source code",
            symbol: "text.alignleft",
            category: "Developer Tools", downloads: "2.1m", hasUpdate: true),
        PluginPackage(
            id: "snapshot-testing", title: "Snapshot Testing", detail: "Reliable visual and value snapshots",
            symbol: "camera.macro", category: "Testing", downloads: "1.7m", hasUpdate: false),
        PluginPackage(
            id: "swift-algorithms", title: "Swift Algorithms", detail: "Sequence and collection algorithms",
            symbol: "point.3.connected.trianglepath.dotted", category: "Data", downloads: "4.9m", hasUpdate: false),
        PluginPackage(
            id: "swift-argument-parser", title: "Argument Parser", detail: "Command-line interfaces in Swift",
            symbol: "terminal", category: "Developer Tools", downloads: "3.3m", hasUpdate: false),
    ]

    private var visiblePackages: [PluginPackage] {
        let query = state.searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        var results = packages.filter { package in
            query.isEmpty
                || "\(package.title) \(package.detail) \(package.category)"
                    .localizedCaseInsensitiveContains(query)
        }

        if state.selectedLibraryCategory != "All Categories" {
            results = results.filter { $0.category == state.selectedLibraryCategory }
        }

        if state.selectedPluginTab == "Installed" {
            results = results.filter { state.installedPackages.contains($0.id) }
        } else if state.selectedPluginTab == "Updates" {
            results = results.filter { package in
                state.installedPackages.contains(package.id) && package.hasUpdate
            }
        }

        switch state.selectedLibrarySort {
        case "Name": results.sort { $0.title.localizedStandardCompare($1.title) == .orderedAscending }
        case "Recently Added": results.reverse()
        default: break
        }
        return results
    }

    var body: some View {
        MockupWindow(title: "Package Library") {
            HStack(spacing: 0) {
                MockupSidebar(rows: sidebarRows, selection: state.selectedPluginTab) { selection in
                    state.selectedPluginTab = tabs.first { $0 == selection } ?? "Discover"
                }

                Divider()

                VStack(alignment: .leading, spacing: 18) {
                    HStack(alignment: .firstTextBaseline) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Discover Packages")
                                .font(.title2.weight(.semibold))
                            Text("Swift packages for your next project")
                                .font(.callout)
                                .foregroundStyle(.secondary)
                        }
                        Spacer(minLength: 12)
                        Label("12,627 packages", systemImage: "shippingbox")
                            .font(.callout.monospacedDigit())
                            .foregroundStyle(.secondary)
                    }

                    HStack(spacing: 12) {
                        GlassSegmentedPicker(
                            tabs,
                            selection: $state.selectedPluginTab,
                            title: { $0 },
                            symbol: { tabSymbol($0) }
                        )
                        .frame(maxWidth: 440)

                        Spacer(minLength: 8)

                        GlassChoiceButton(
                            symbol: "arrow.up.arrow.down",
                            selection: $state.selectedLibrarySort,
                            options: sortOptions,
                            title: { $0 },
                            section: { $0 == "Relevance" ? "Recommended" : "Sort By" }
                        )
                    }

                    HStack(spacing: 12) {
                        GlassSearchField(
                            text: $state.searchText,
                            prompt: "Search packages",
                            clearLabel: "Clear package search"
                        )

                        GlassChoiceButton(
                            symbol: "line.3.horizontal.decrease.circle",
                            selection: $state.selectedLibraryCategory,
                            options: categories,
                            title: { $0 },
                            section: { $0 == "All Categories" ? "Browse" : "Category" }
                        )
                    }

                    if visiblePackages.isEmpty {
                        ContentUnavailableView.search(text: state.searchText)
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                    } else {
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 14) {
                            ForEach(visiblePackages) { package in
                                PluginPackageCard(
                                    package: package,
                                    isInstalled: state.installedPackages.contains(package.id),
                                    state: state
                                ) {
                                    if state.installedPackages.contains(package.id) {
                                        state.installedPackages.remove(package.id)
                                    } else {
                                        state.installedPackages.insert(package.id)
                                    }
                                }
                            }
                        }
                    }

                    HStack(spacing: 8) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(.green)
                        Text("Package index updated just now")
                        Spacer()
                        Text("Showing \(visiblePackages.count) packages")
                            .monospacedDigit()
                    }
                    .font(.caption)
                    .foregroundStyle(.secondary)
                }
                .padding(22)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            }
        }
    }

    private func tabSymbol(_ tab: String) -> String {
        switch tab {
        case "Installed": "checkmark.circle"
        case "Updates": "arrow.down.circle"
        default: "sparkle.magnifyingglass"
        }
    }
}

private struct PluginPackageCard: View {
    let package: PluginPackage
    let isInstalled: Bool
    @Bindable var state: PlaygroundState
    let toggleInstalled: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: package.symbol)
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(package.id == "glasskit" ? Color.white : Color.accentColor)
                    .frame(width: 44, height: 44)
                    .glassSurface(
                        state.surfaceShape.shape,
                        interactive: state.surfaceIsInteractive,
                        tint: package.id == "glasskit" ? state.surfaceTint.color : nil
                    )

                VStack(alignment: .leading, spacing: 3) {
                    Text(package.title)
                        .font(.headline)
                    Text(package.category)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer(minLength: 2)
                if package.hasUpdate && isInstalled {
                    Circle().fill(.green).frame(width: 7, height: 7)
                        .help("Update available")
                }
            }

            Text(package.detail)
                .font(.callout)
                .foregroundStyle(.secondary)
                .lineLimit(2)
                .frame(maxWidth: .infinity, minHeight: 38, alignment: .topLeading)

            HStack {
                Label(package.downloads, systemImage: "arrow.down.to.line")
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(.secondary)
                Spacer(minLength: 8)
                Button(isInstalled ? "Added" : "Add", systemImage: isInstalled ? "checkmark" : "plus") {
                    toggleInstalled()
                }
                .controlSize(state.buttonSize.controlSize)
                .glassButtonStyle(prominent: state.isButtonProminent && !isInstalled)
                .disabled(!state.isButtonEnabled)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, minHeight: 158, alignment: .topLeading)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(.white.opacity(0.1), lineWidth: 1)
        }
    }
}
