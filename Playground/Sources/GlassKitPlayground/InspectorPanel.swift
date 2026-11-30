// SPDX-License-Identifier: MIT

import GlassKit
import SwiftUI

struct InspectorPanel: View {
    @Bindable var state: PlaygroundState

    private var page: PlaygroundPage { state.selectedPage ?? .glassSurface }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                HStack {
                    Label("Inspector", systemImage: "slider.horizontal.3")
                        .font(.headline)
                    Spacer()
                    Button {
                        state.resetAll()
                    } label: {
                        Label("Reset", systemImage: "arrow.counterclockwise")
                            .labelStyle(.iconOnly)
                    }
                    .help("Reset all Playground controls")
                }

                Text("Adjust the selected component. Changes appear in the preview immediately.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)

                Divider()

                VStack(alignment: .leading, spacing: 18) {
                    Text("\(page.title) Controls")
                        .font(.subheadline.weight(.semibold))
                    sampleControls
                }
            }
            .padding(18)
        }
        .background(.bar)
    }

    @ViewBuilder
    private var sampleControls: some View {
        switch page {
        case .pluginLibrary:
            Picker("Section", selection: $state.selectedPluginTab) {
                ForEach(["Discover", "Installed", "Updates"], id: \.self) { tab in
                    Text(tab).tag(tab)
                }
            }
            TextField("Search packages", text: $state.searchText)
            Picker("Sort by", selection: $state.selectedLibrarySort) {
                ForEach(["Relevance", "Recently Added", "Name"], id: \.self) { option in
                    Text(option).tag(option)
                }
            }
            Picker("Category", selection: $state.selectedLibraryCategory) {
                ForEach(["All Categories", "Interface", "Data", "Developer Tools", "Testing"], id: \.self) { category in
                    Text(category).tag(category)
                }
            }
            Toggle("Prominent add buttons", isOn: $state.isButtonProminent)
            Toggle("Add buttons enabled", isOn: $state.isButtonEnabled)
            Divider()
            Picker("Icon shape", selection: $state.surfaceShape) {
                ForEach(SurfaceShapeOption.allCases) { shape in
                    Text(shape.title).tag(shape)
                }
            }
            Picker("Icon tint", selection: $state.surfaceTint) {
                ForEach(TintOption.allCases) { tint in
                    Text(tint.title).tag(tint)
                }
            }
            Toggle("Interactive glass surface", isOn: $state.surfaceIsInteractive)

        case .fileBrowser:
            Toggle("Navigation group", isOn: $state.showsNavigationSlots)
            Toggle("Action group", isOn: $state.showsActionSlots)
            Picker("View", selection: $state.selectedFileLayout) {
                ForEach(["Icons", "List"], id: \.self) { layout in
                    Text(layout).tag(layout)
                }
            }
            Picker("Sort by", selection: $state.selectedFileSort) {
                ForEach(["Name", "Date Modified", "Kind"], id: \.self) { option in
                    Text(option).tag(option)
                }
            }
            TextField("Search files", text: $state.searchText)
            Divider()
            Picker("Selection shape", selection: $state.surfaceShape) {
                ForEach(SurfaceShapeOption.allCases) { shape in
                    Text(shape.title).tag(shape)
                }
            }
            Picker("Selection tint", selection: $state.surfaceTint) {
                ForEach(TintOption.allCases) { tint in
                    Text(tint.title).tag(tint)
                }
            }
            Toggle("Interactive selection", isOn: $state.surfaceIsInteractive)

        case .documentEditor:
            Toggle("Navigation group", isOn: $state.showsPrimaryMorphGroup)
            Toggle("Editing group", isOn: $state.showsSecondaryMorphGroup)
            Picker("Section", selection: $state.selectedDocumentSection) {
                ForEach(["Draft", "Preview", "History"], id: \.self) { section in
                    Text(section).tag(section)
                }
            }
            Picker("Outline item", selection: $state.selectedDocumentOutline) {
                ForEach(["Introduction", "Materials", "Interaction", "Fallback"], id: \.self) { item in
                    Text(item).tag(item)
                }
            }
            TextField("Document title", text: $state.textFieldValue)
            Toggle("Prominent publish button", isOn: $state.isButtonProminent)
            Toggle("Publish button enabled", isOn: $state.isButtonEnabled)

        case .glassSurface:
            Picker("Shape", selection: $state.surfaceShape) {
                ForEach(SurfaceShapeOption.allCases) { shape in
                    Text(shape.title).tag(shape)
                }
            }

            Picker("Tint", selection: $state.surfaceTint) {
                ForEach(TintOption.allCases) { tint in
                    Text(tint.title).tag(tint)
                }
            }

            Toggle("Interactive surface", isOn: $state.surfaceIsInteractive)

        case .buttons:
            Toggle("Prominent", isOn: $state.isButtonProminent)
            Picker("Control size", selection: $state.buttonSize) {
                ForEach(ButtonSizeOption.allCases) { size in
                    Text(size.title).tag(size)
                }
            }
            Toggle("Enabled", isOn: $state.isButtonEnabled)

        case .pressMotion:
            Picker("Press style", selection: $state.pressStyle) {
                ForEach(GlassPressStyle.allCases, id: \.self) { style in
                    Text(style.rawValue.capitalized).tag(style)
                }
            }
            Toggle("Simulate a held press", isOn: $state.simulatesPress)
            if state.simulatesPress {
                SliderControl(
                    title: "Drag distance",
                    value: $state.pressDragDistance,
                    range: -150...150,
                    valueText: "\(Int(state.pressDragDistance)) pt"
                )
            }

        case .liquidBar:
            Picker("Melt style", selection: $state.meltStyle) {
                ForEach(GlassMeltStyle.allCases, id: \.self) { style in
                    Text(style.rawValue.capitalized).tag(style)
                }
            }
            Toggle("Navigation group", isOn: $state.showsNavigationSlots)
            Toggle("Action group", isOn: $state.showsActionSlots)
            Toggle("Search slot", isOn: $state.showsSearchSlot)

        case .morphingBar:
            Toggle("Navigation group", isOn: $state.showsPrimaryMorphGroup)
            Toggle("Editing group", isOn: $state.showsSecondaryMorphGroup)

        case .segmentedPicker:
            Toggle("Show titles", isOn: $state.showsSegmentTitles)
            Picker("Selection", selection: $state.selectedSegment) {
                ForEach(["Browse", "Activity", "Settings"], id: \.self) { option in
                    Text(option).tag(option)
                }
            }

        case .searchField:
            TextField("Search text", text: $state.searchText)
            Button("Clear query") { state.searchText = "" }

        case .choiceButton:
            Picker("Selected option", selection: $state.selectedChoice) {
                ForEach(["Automatic", "Always", "Never"], id: \.self) { choice in
                    Text(choice).tag(choice)
                }
            }

        case .textField:
            TextField("Field value", text: $state.textFieldValue)

        case .rollingValues:
            SliderControl(
                title: "Progress",
                value: $state.rollingValue,
                range: 0...100,
                valueText: "\(Int(state.rollingValue))%"
            )
            Toggle("Indeterminate progress", isOn: $state.showsIndeterminateProgress)

        case .customSample:
            VStack(alignment: .leading, spacing: 6) {
                Text("Edit this sample, then run `./run.sh` to rebuild:")
                Text("Playground/Sources/GlassKitPlayground/Samples/CustomSample.swift")
                    .font(.caption.monospaced())
                    .textSelection(.enabled)
            }
            .font(.callout)
            .foregroundStyle(.secondary)
            .fixedSize(horizontal: false, vertical: true)
        }
    }
}

private struct SliderControl: View {
    let title: String
    @Binding var value: Double
    let range: ClosedRange<Double>
    let valueText: String

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(title)
                Spacer()
                Text(valueText)
                    .monospacedDigit()
                    .foregroundStyle(.secondary)
            }
            Slider(value: $value, in: range)
        }
    }
}
