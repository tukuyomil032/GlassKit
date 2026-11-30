// SPDX-License-Identifier: MIT

import GlassKit
import SwiftUI

/// Edit this view to try a component of your own, then rebuild the Playground.
struct CustomSample: View {
    @State private var selection = "Components"

    var body: some View {
        VStack(spacing: 20) {
            Text("Your GlassKit sample")
                .font(.title2.weight(.semibold))

            GlassGroup {
                HStack(spacing: 12) {
                    Button("Add sample", systemImage: "plus") {}
                        .glassButtonStyle(prominent: true)

                    GlassChoiceButton(
                        symbol: "square.grid.2x2",
                        selection: $selection,
                        options: ["Components", "Motion", "Controls"],
                        title: { $0 }
                    )
                }
            }

            Text("Selected: \(selection)")
                .font(.callout)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}
