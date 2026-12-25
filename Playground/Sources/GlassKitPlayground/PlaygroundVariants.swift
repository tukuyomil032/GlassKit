// SPDX-License-Identifier: MIT

import GlassKit
import SwiftUI

/// Looks of one part that can be compared by their short names.
protocol PlaygroundVariant: CaseIterable, Hashable, RawRepresentable
where AllCases: RandomAccessCollection, RawValue == String {
    /// Prefix of its strings: `<group>.<case>` and `<group>.<case>.summary`.
    static var group: String { get }
}

extension PlaygroundVariant {
    @MainActor var title: String { text("\(Self.group).\(rawValue)") }
    @MainActor var summary: String { text("\(Self.group).\(rawValue).summary") }
}

/// How held glass moves (GlassPressStyle).
enum PressVariant: String, PlaygroundVariant {
    case system, spring

    static let group = "press"

    var style: GlassPressStyle {
        self == .system ? .system : .spring
    }
}

/// Who melts and tears glass (GlassMeltStyle).
enum MeltVariant: String, PlaygroundVariant {
    case apple, custom

    static let group = "melt"

    var style: GlassMeltStyle { self == .apple ? .system : .custom }
}

/// How a breadcrumb draws its crumbs (GlassBreadcrumbLook).
enum CrumbLookVariant: String, PlaygroundVariant {
    case glass, plain

    static let group = "crumbLook"

    var look: GlassBreadcrumbLook { self == .glass ? .glass : .plain }
}

/// A part's variants as a sliding switch, with what the chosen one does below.
struct VariantPicker<Variant: PlaygroundVariant>: View {
    let label: String
    @Binding var selection: Variant

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 12) {
                Text(label)
                    .font(.callout.weight(.semibold))
                    .frame(width: 96, alignment: .leading)
                GlassSegmentedPicker(Array(Variant.allCases), selection: $selection, title: { $0.title })
                    .fixedSize()
            }
            Text(selection.summary)
                .font(.callout)
                .foregroundStyle(.secondary)
                .padding(.leading, 108)
                .contentTransition(.opacity)
                .animation(Motion.standard, value: selection)
        }
    }
}
