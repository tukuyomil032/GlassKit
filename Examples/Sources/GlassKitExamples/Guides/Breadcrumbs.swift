// SPDX-License-Identifier: MIT

import GlassKit
import SwiftUI

// docs:begin crumbs-basic
struct FolderPath: View {
    @State private var path = ["Home", "Projects"]

    var body: some View {
        VStack(spacing: 18) {
            GlassBreadcrumbBar(
                path: path,
                open: { depth in path = Array(path.prefix(depth + 1)) },
                drop: { _, _ in false },
                label: { depth, title in
                    Label(title, systemImage: depth == 0 ? "house.fill" : "folder.fill")
                }
            )
            .frame(height: 30)
            Button("Open Website/Images") { path = ["Home", "Projects", "Website", "Images"] }
                .glassButtonStyle()
        }
    }
}
// docs:end crumbs-basic

// docs:begin crumbs-drop
struct DropPath: View {
    let path = ["Home", "Projects", "Website"]
    @State private var note = "Drag the file onto a folder"

    var body: some View {
        VStack(spacing: 18) {
            Label("Notes.txt", systemImage: "doc.fill").draggable("Notes.txt")
            GlassBreadcrumbBar(
                path: path,
                open: { _ in },
                drop: { depth, items in
                    note = "Moved \(items.joined(separator: ", ")) to \(path[depth])"
                    return true
                },
                label: { _, title in Text(title) })
            Text(note).font(.caption).foregroundStyle(.secondary)
        }
    }
}
// docs:end crumbs-drop

struct PlainPath: View {
    let path = ["Home", "Projects", "Website"]

    var body: some View {
        // docs:begin crumbs-plain
        GlassBreadcrumbBar(
            path: path, look: .plain, open: { _ in }, drop: { _, _ in false },
            label: { _, title in Text(title) })
        // docs:end crumbs-plain
    }
}

extension Example {
    static let breadcrumbs: [Example] = [
        Example("crumbs-basic", height: 140, duration: 4.6) {
            FolderPath()
        } play: { hand in
            await hand.wait(0.3)
            await hand.click("Open Website/Images")
            await hand.wait(1)
            await hand.click("Projects")
            await hand.wait(0.8)
            await hand.rest()
        },
        Example("crumbs-drop", height: 160, duration: 4.4) {
            DropPath()
        } play: { hand in
            await hand.wait(0.2)
            await hand.drag(
                "Notes.txt", as: "Notes.txt", over: [("Projects", 0)],
                image: Label("Notes.txt", systemImage: "doc.fill").opacity(0.6).offset(x: 12, y: 16))
            await hand.wait(0.8)
            await hand.rest()
        },
        Example("crumbs-plain", height: 80) { PlainPath() },
    ]
}
