// SPDX-License-Identifier: MIT

import GlassKit
import SwiftUI

// docs:begin tear-basic
struct MessageField: View {
    @State private var message = ""
    @State private var isAwayFromEnd = false

    var body: some View {
        VStack(spacing: 20) {
            GlassTearOff(isTorn: isAwayFromEnd) {
                TextField("Message", text: $message)
                    .textFieldStyle(.plain)
                    .padding(.horizontal, 16)
                    .frame(width: 280, height: 40)
            } piece: {
                Button {
                    isAwayFromEnd = false
                } label: {
                    Image(systemName: "arrow.down").frame(maxWidth: .infinity, maxHeight: .infinity)
                        .contentShape(Circle())
                }
                .buttonStyle(.plain)
                .help("Jump to latest")
            }
            Button("Scroll up") { isAwayFromEnd = true }
                .glassButtonStyle()
        }
    }
}
// docs:end tear-basic

// docs:begin dent-basic
struct FolderTile: View {
    @State private var isTargeted = false
    @State private var count = 3

    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: "folder.fill").font(.system(size: 44)).foregroundStyle(.blue)
            Text("Archive (\(count))").font(.callout)
        }
        .padding(8)
        .glassDropDent(isTargeted: isTargeted)
        .dropDestination(for: String.self) { files, _ in
            count += files.count
            return true
        } isTargeted: {
            isTargeted = $0
        }
    }
}
// docs:end dent-basic

private struct DentStage: View {
    var body: some View {
        HStack(spacing: 90) {
            Label("Notes.txt", systemImage: "doc.fill")
            FolderTile()
        }
    }
}

extension Example {
    static let tearOff: [Example] = [
        Example("tear-basic", height: 200, duration: 4.4) {
            MessageField().padding(.top, 40)
        } play: { hand in
            await hand.wait(0.3)
            await hand.click("Scroll up")
            await hand.wait(1)
            await hand.click("Jump to latest")
            await hand.wait(0.7)
            await hand.rest()
        },
        Example("dent-basic", height: 140, duration: 4) {
            DentStage()
        } play: { hand in
            await hand.wait(0.2)
            await hand.drag(
                "Notes.txt", as: "Notes.txt", over: [("Archive (3)", 0)],
                image: Label("Notes.txt", systemImage: "doc.fill").opacity(0.6).offset(x: 12, y: 16))
            await hand.wait(0.6)
            await hand.rest()
        },
    ]
}
