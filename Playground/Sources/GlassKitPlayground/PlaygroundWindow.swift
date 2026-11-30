// SPDX-License-Identifier: MIT

import SwiftUI

struct PlaygroundWindow: View {
    @State private var state = PlaygroundState()

    var body: some View {
        NavigationSplitView {
            ComponentNavigation(state: state)
                .navigationSplitViewColumnWidth(min: 210, ideal: 230, max: 270)
        } detail: {
            HStack(alignment: .top, spacing: 0) {
                PreviewCanvas(state: state)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .frame(maxHeight: .infinity, alignment: .top)

                if state.isInspectorVisible {
                    Divider()
                    InspectorPanel(state: state)
                        .frame(width: 320)
                }
            }
            .toolbar {
                ToolbarItemGroup(placement: .primaryAction) {
                    Menu {
                        ForEach(RenderingMode.allCases) { mode in
                            Button {
                                state.renderingMode = mode
                            } label: {
                                if state.renderingMode == mode {
                                    Label(mode.title, systemImage: "checkmark")
                                } else {
                                    Text(mode.title)
                                }
                            }
                        }
                    } label: {
                        Label(state.renderingMode.shortTitle, systemImage: "drop")
                    }
                    .help("Rendering mode")

                    Menu {
                        ForEach(AppearanceMode.allCases) { mode in
                            Button {
                                state.appearanceMode = mode
                            } label: {
                                if state.appearanceMode == mode {
                                    Label(mode.title, systemImage: "checkmark")
                                } else {
                                    Text(mode.title)
                                }
                            }
                        }
                    } label: {
                        Label(state.appearanceMode.title, systemImage: "circle.lefthalf.filled")
                    }
                    .help("Appearance")

                    Toggle(isOn: $state.reducesMotion) {
                        Label("Reduce Motion", systemImage: "figure.walk.motion")
                    }
                    .toggleStyle(.button)
                    .labelStyle(.iconOnly)
                    .help("Reduce Motion")

                    Menu {
                        Button("Normal Speed") { state.slowdown = 1 }
                        Button("Half Speed") { state.slowdown = 2 }
                        Button("Quarter Speed") { state.slowdown = 4 }
                    } label: {
                        Label(state.speedTitle, systemImage: "speedometer")
                    }
                    .help("Animation speed")

                    Button {
                        state.isInspectorVisible.toggle()
                    } label: {
                        Label("Inspector", systemImage: "sidebar.trailing")
                    }
                    .help("Show or hide the Inspector")
                }
            }
        }
        .navigationSplitViewStyle(.balanced)
        .environment(\.glassAppearance, state.glassAppearance)
        .environment(\.glassPressStyle, state.pressStyle)
        .environment(\.glassMeltStyle, state.meltStyle)
        .preferredColorScheme(state.appearanceMode.colorScheme)
        .frame(minWidth: 1360, minHeight: 840)
    }
}
