// SPDX-License-Identifier: MIT

import GlassKit
import SwiftUI

// docs:begin input-search
struct FruitSearch: View {
    @State private var query = ""
    private let fruits = ["Apple", "Banana", "Blueberry", "Cherry"]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            GlassSearchField(text: $query, prompt: "Search fruit", clearLabel: "Clear")
            ForEach(matches, id: \.self) { Text($0).padding(.leading, 12) }
        }
        .frame(width: 240, height: 150, alignment: .top)
        .animation(Motion.snappy, value: matches)
    }

    private var matches: [String] {
        query.isEmpty ? fruits : fruits.filter { $0.localizedCaseInsensitiveContains(query) }
    }
}
// docs:end input-search

// docs:begin input-text
struct NameField: View {
    @State private var name = ""
    @State private var saved: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            GlassTextField("Name", text: $name) { saved = name }
            Text(saved.map { "Saved as \($0)" } ?? "Press Return to save")
                .font(.caption)
                .foregroundStyle(.secondary)
                .padding(.leading, 12)
        }
        .frame(width: 240)
    }
}
// docs:end input-text

extension Example {
    static let input: [Example] = [
        Example("input-search", height: 200, duration: 5) {
            FruitSearch()
        } play: { hand in
            await hand.wait(0.3)
            await hand.focus("Search fruit")
            await hand.type("berry")
            await hand.wait(0.8)
            await hand.click("Clear")
            await hand.wait(0.3)
            await hand.rest()
        },
        Example("input-text", height: 130, duration: 4) {
            NameField()
        } play: { hand in
            await hand.wait(0.3)
            await hand.focus("Name")
            await hand.type("Robin")
            await hand.wait(0.3)
            hand.pressReturn()
            await hand.wait(0.7)
            await hand.rest()
        },
    ]
}
