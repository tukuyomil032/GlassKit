// SPDX-License-Identifier: MIT

import SwiftUI

extension View {
    /// The popover of every GlassKit part. It is attached only while open: a
    /// popover modifier on a toolbar item fails AppKit's size check while
    /// windows are restored.
    func glassPopover(isPresented: Binding<Bool>, @ViewBuilder content: @escaping () -> some View) -> some View {
        background {
            if isPresented.wrappedValue {
                GlassPopoverAnchor(isPresented: isPresented, popover: content)
            }
        }
    }
}

/// Opens its popover once it is on screen. A popover that is attached with its
/// flag already true appears at once, without AppKit's opening animation.
private struct GlassPopoverAnchor<Popover: View>: View {
    @Binding var isPresented: Bool
    @ViewBuilder let popover: () -> Popover
    @State private var isShown = false

    var body: some View {
        Color.clear
            .popover(isPresented: shown, arrowEdge: .bottom, content: popover)
            .onAppear { isShown = true }
            .accessibilityHidden(true)
    }

    private var shown: Binding<Bool> {
        Binding(
            get: { isShown },
            set: { shows in
                isShown = shows
                if !shows { isPresented = false }
            })
    }
}
