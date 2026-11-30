// SPDX-License-Identifier: MIT

import SwiftUI

struct ComponentNavigation: View {
    @Bindable var state: PlaygroundState

    var body: some View {
        List(selection: $state.selectedPage) {
            Section("App Previews") {
                ForEach(PlaygroundPage.appPreviews) { page in
                    Label(page.title, systemImage: page.symbol)
                        .tag(page)
                }
            }

            Section("Components") {
                ForEach(PlaygroundPage.components) { page in
                    Label(page.title, systemImage: page.symbol)
                        .tag(page)
                }
            }
        }
        .listStyle(.sidebar)
        .safeAreaInset(edge: .bottom) {
            HStack(spacing: 8) {
                Circle()
                    .fill(state.renderingMode == .systemGlass ? .green : .orange)
                    .frame(width: 8, height: 8)
                VStack(alignment: .leading, spacing: 2) {
                    Text(state.renderingMode.title)
                        .font(.caption.weight(.semibold))
                    Text("macOS 26+ · Swift 6.2")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
                Spacer(minLength: 0)
            }
            .padding(14)
            .background(.bar)
        }
    }
}
