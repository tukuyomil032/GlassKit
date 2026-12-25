// SPDX-License-Identifier: MIT

import GlassKit
import SwiftUI

/// GlassSegmentedPicker in content, next to the system control in the toolbar,
/// where macOS draws it in Liquid Glass itself.
struct SegmentedSample: View {
    @State private var tab = "browse"
    @State private var source = "all"

    private static let tabs = ["browse", "saved"]
    private static let sources = ["all", "shared", "recent"]

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            GlassSegmentedPicker(
                Self.tabs, selection: $tab, title: { text("tab.\($0)") },
                symbol: { $0 == "browse" ? "magnifyingglass" : "bookmark" }, style: .glassKit)
            GlassSegmentedPicker(
                Self.sources, selection: $source, title: { text("source.\($0)") }, style: .glassKit)
            Text(text("segmented.toolbar")).font(.caption).foregroundStyle(.secondary).padding(.top, 6)
        }
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Picker(text("part.segmented"), selection: $source) {
                    ForEach(Self.sources, id: \.self) { Text(text("source.\($0)")).tag($0) }
                }
                .pickerStyle(.segmented)
                .labelsHidden()
            }
        }
    }
}

struct SearchSample: View {
    @State private var query = ""

    var body: some View {
        GlassSearchField(text: $query, prompt: text("search.prompt"), clearLabel: text("search.clear"))
            .frame(maxWidth: 440)
    }
}

struct ChoiceSample: View {
    @State private var category = "all"
    @State private var sort = "relevance"

    static let categories = ["all", "design", "developer", "photo", "productivity", "utilities"]
    static let sorts = ["relevance", "downloads", "updated", "newest"]

    var body: some View {
        HStack {
            GlassChoiceButton(
                symbol: "line.3.horizontal.decrease.circle", selection: $category, options: Self.categories,
                title: { text("category.\($0)") })
            GlassChoiceButton(
                symbol: "arrow.up.arrow.down", selection: $sort, options: Self.sorts, title: { text("sort.\($0)") })
        }
    }
}

struct ButtonsSample: View {
    var body: some View {
        HStack {
            Button(text("buttons.install"), systemImage: "arrow.down") {}
                .glassButtonStyle(prominent: true)
            Button(text("buttons.cancel")) {}
                .glassButtonStyle()
            Button(text("buttons.finder"), systemImage: "folder") {}
                .glassButtonStyle()
            Button(text("buttons.disabled")) {}
                .glassButtonStyle()
                .disabled(true)
        }
    }
}

struct TextFieldSample: View {
    @State private var name = ""

    var body: some View {
        HStack {
            GlassTextField(text("textField.name"), text: $name)
            Button(text("textField.add")) { name = "" }
                .glassButtonStyle(prominent: true)
                .disabled(name.isEmpty)
        }
        .frame(maxWidth: 440)
    }
}

/// Rolling digits and a rolling percentage.
struct NumbersSample: View {
    @State private var number = 42.0
    @State private var progress = 0.35

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 12) {
                Text(number.formatted(.number.precision(.fractionLength(0))))
                    .font(.system(size: 44, weight: .semibold, design: .rounded))
                    .rollingNumber(number)
                Stepper(text("numbers.value"), value: $number, in: 0...10_000, step: 7).labelsHidden()
                Button(text("numbers.random")) { number = Double(Int.random(in: 0...9_999)) }
                    .glassButtonStyle()
            }
            RollingPercent(label: text("numbers.downloading"), fraction: progress).frame(maxWidth: 440)
            Slider(value: $progress, in: 0...1) { Text(text("numbers.downloading")) }
                .labelsHidden()
                .frame(maxWidth: 440)
        }
    }
}
