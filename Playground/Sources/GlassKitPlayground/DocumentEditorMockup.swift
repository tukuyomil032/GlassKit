// SPDX-License-Identifier: MIT

import GlassKit
import SwiftUI

struct DocumentEditorMockup: View {
    @Bindable var state: PlaygroundState
    @State private var lastAction = "All changes saved"

    private let sections = ["Draft", "Preview", "History"]
    private let outline = ["Introduction", "Materials", "Interaction", "Fallback"]

    private var navigationItems: [GlassBarItem] {
        [
            GlassBarItem(id: "back", title: "Back", symbol: "chevron.left") {
                lastAction = "Back to documents"
            },
            GlassBarItem(id: "forward", title: "Forward", symbol: "chevron.right") {
                lastAction = "Moved forward"
            },
        ]
    }

    private var editingItems: [GlassBarItem] {
        [
            GlassBarItem(id: "format", title: "Format", symbol: "textformat") {
                lastAction = "Formatting tools opened"
            },
            GlassBarItem(id: "share", title: "Share", symbol: "square.and.arrow.up") {
                lastAction = "Share sheet ready"
            },
            GlassBarItem(id: "more", title: "More", symbol: "ellipsis") {
                lastAction = "More actions"
            },
        ]
    }

    private var groups: [GlassBarGroup] {
        var result = [GlassBarGroup]()
        if state.showsPrimaryMorphGroup {
            result.append(GlassBarGroup(id: "navigation", items: navigationItems))
        }
        if state.showsSecondaryMorphGroup {
            result.append(GlassBarGroup(id: "editing", items: editingItems))
        }
        return result
    }

    var body: some View {
        MockupWindow(title: "Notes — GlassKit Guide") {
            VStack(spacing: 0) {
                HStack {
                    MorphingBar(groups: groups)
                    Spacer()
                    Text(lastAction)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 12)

                Divider()

                HStack(spacing: 0) {
                    editorSidebar
                    Divider()

                    VStack(alignment: .leading, spacing: 20) {
                        HStack(spacing: 12) {
                            GlassSegmentedPicker(
                                sections,
                                selection: $state.selectedDocumentSection,
                                title: { $0 }
                            )
                            .frame(maxWidth: 420)

                            Spacer(minLength: 8)

                            Button("Share", systemImage: "square.and.arrow.up") {
                                lastAction = "Share sheet ready"
                            }
                            .glassButtonStyle()
                        }

                        VStack(alignment: .leading, spacing: 12) {
                            Text("DOCUMENT TITLE")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.secondary)
                            GlassTextField("Document title", text: $state.textFieldValue) {
                                lastAction = "Title updated"
                            }
                            .font(.title2.weight(.semibold))
                            .frame(maxWidth: 620)
                        }

                        HStack(alignment: .top, spacing: 20) {
                            VStack(alignment: .leading, spacing: 12) {
                                Text(state.selectedDocumentOutline)
                                    .font(.title3.weight(.semibold))
                                Text(sectionCopy)
                                    .font(.body)
                                    .lineSpacing(5)
                                    .foregroundStyle(.secondary)

                                VStack(alignment: .leading, spacing: 8) {
                                    Text("A surface that responds to context")
                                        .font(.headline)
                                    Text(
                                        """
                                        GlassKit keeps material, shape, and motion in reusable SwiftUI
                                        components. Adjust each value in the Inspector to see it in
                                        this document.
                                        """
                                    )
                                    .font(.callout)
                                    .foregroundStyle(.secondary)
                                }
                                .padding(18)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .glassSurface(
                                    RoundedRectangle(cornerRadius: 16, style: .continuous),
                                    interactive: state.surfaceIsInteractive,
                                    tint: state.surfaceTint.color
                                )
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)

                            VStack(alignment: .leading, spacing: 8) {
                                Text("PUBLISH")
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(.secondary)
                                Button("Publish", systemImage: "arrow.up.right") {
                                    lastAction = "Ready to publish"
                                }
                                .controlSize(state.buttonSize.controlSize)
                                .glassButtonStyle(prominent: state.isButtonProminent)
                                .disabled(!state.isButtonEnabled)

                                Text("Private draft")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            .padding(14)
                            .frame(width: 160, alignment: .leading)
                            .background(.quaternary, in: RoundedRectangle(cornerRadius: 14))
                        }

                        Spacer(minLength: 0)
                    }
                    .padding(24)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                }
            }
        }
    }

    private var editorSidebar: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("OUTLINE")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
                .padding(.horizontal, 10)
                .padding(.top, 6)

            ForEach(outline, id: \.self) { item in
                Button {
                    state.selectedDocumentOutline = item
                } label: {
                    Text(item)
                        .font(.callout)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 8)
                        .background {
                            if state.selectedDocumentOutline == item {
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(.tint.opacity(0.16))
                            }
                        }
                }
                .buttonStyle(.plain)
            }

            Spacer(minLength: 0)

            Label("Synced", systemImage: "checkmark.icloud")
                .font(.caption)
                .foregroundStyle(.secondary)
                .padding(.horizontal, 8)
        }
        .padding(12)
        .frame(width: 190, alignment: .leading)
        .background(.bar.opacity(0.48))
    }

    private var sectionCopy: String {
        switch state.selectedDocumentSection {
        case "Preview": "A live document view composed from the same reusable controls."
        case "History": "Changes appear here as you tune the interface in the Inspector."
        default: "A practical guide to building interfaces with reusable glass components."
        }
    }
}
