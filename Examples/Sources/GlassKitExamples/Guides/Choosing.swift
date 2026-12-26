// SPDX-License-Identifier: MIT

import GlassKit
import SwiftUI

// docs:begin choose-segments
struct RangePicker: View {
    @State private var range = "Week"

    var body: some View {
        GlassSegmentedPicker(["Day", "Week", "Month"], selection: $range, title: { $0 })
    }
}
// docs:end choose-segments

// docs:begin choose-symbols
enum Layout: String, CaseIterable {
    case grid, list, columns

    var symbol: String {
        switch self {
        case .grid: "square.grid.2x2"
        case .list: "list.bullet"
        case .columns: "rectangle.split.3x1"
        }
    }
}

struct LayoutPicker: View {
    @State private var layout = Layout.grid

    var body: some View {
        GlassSegmentedPicker(
            Layout.allCases, selection: $layout, title: { $0.rawValue.capitalized }, symbol: { $0.symbol },
            showsTitles: false)
    }
}
// docs:end choose-symbols

// docs:begin choose-button
struct SortButton: View {
    @State private var sort = "Name"

    var body: some View {
        GlassChoiceButton(
            symbol: "arrow.up.arrow.down", selection: $sort, options: ["Name", "Kind", "Created", "Modified"],
            title: { $0 },
            section: { ["Created", "Modified"].contains($0) ? "Date" : "File" })
    }
}
// docs:end choose-button

// docs:begin choose-list
struct ThemeButton: View {
    @State private var theme = "Automatic"
    @State private var isOpen = false

    var body: some View {
        Button("Theme: \(theme)") { isOpen = true }
            .glassButtonStyle()
            .popover(isPresented: $isOpen, arrowEdge: .bottom) {
                VStack(spacing: 0) {
                    GlassChoiceList(options: ["Automatic", "Light", "Dark"], selection: theme, title: { $0 }) {
                        theme = $0
                        isOpen = false
                    }
                    Divider()
                    Button("More Themes…") { isOpen = false }
                        .buttonStyle(.link)
                        .padding(8)
                }
            }
    }
}
// docs:end choose-list

extension Example {
    static let choosing: [Example] = [
        Example("choose-segments", height: 110, duration: 5.4) {
            RangePicker()
        } play: { hand in
            await hand.wait(0.3)
            await hand.click("Month")
            await hand.wait(0.4)
            await hand.pull("Month", by: CGSize(width: -120, height: 0))
            await hand.wait(0.2)
            await hand.click("Week", over: 0.4)
            await hand.wait(0.2)
            await hand.rest()
        },
        Example("choose-symbols", height: 110, duration: 3.6) {
            LayoutPicker()
        } play: { hand in
            await hand.wait(0.3)
            await hand.click("Columns")
            await hand.wait(0.5)
            await hand.click("Grid")
            await hand.wait(0.3)
            await hand.rest()
        },
        Example("choose-button", height: 290, duration: 5) {
            SortButton().padding(.bottom, 210)
        } play: { hand in
            await hand.wait(0.3)
            await hand.click("Name")
            await hand.wait(0.7)
            await hand.click("Modified")
            await hand.wait(0.9)
            await hand.rest()
        },
        Example("choose-list", height: 240, duration: 4.4) {
            ThemeButton().padding(.bottom, 170)
        } play: { hand in
            await hand.wait(0.3)
            await hand.click("Theme: Automatic")
            await hand.wait(0.7)
            await hand.click("Dark")
            await hand.wait(0.6)
            await hand.rest()
        },
    ]
}
