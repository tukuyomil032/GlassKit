// SPDX-License-Identifier: MIT

import GlassKit
import SwiftUI

// docs:begin start-view
struct ContentView: View {
    @State private var section = "Servers"
    @State private var query = ""
    @State private var count = 3

    var body: some View {
        VStack(spacing: 20) {
            GlassSegmentedPicker(["Servers", "Worlds"], selection: $section, title: { $0 })
            GlassSearchField(text: $query, prompt: "Search \(section.lowercased())", clearLabel: "Clear")
                .frame(width: 260)
            Text("\(count) \(section.lowercased())")
                .font(.title2)
                .rollingNumber(Double(count))
            Button("Add", systemImage: "plus") { count += 1 }
                .glassButtonStyle(prominent: true)
        }
        .padding(40)
        .environment(\.glassMeltStyle, .system)
    }
}
// docs:end start-view

extension Example {
    static let start: [Example] = [
        Example("start-view", height: 270, duration: 4.6) {
            ContentView()
        } play: { hand in
            await hand.wait(0.3)
            await hand.click("Worlds")
            await hand.wait(0.5)
            await hand.click("Add")
            await hand.wait(0.7)
            await hand.click("Add", over: 0.2)
            await hand.wait(0.7)
            await hand.rest()
        }
    ]
}
