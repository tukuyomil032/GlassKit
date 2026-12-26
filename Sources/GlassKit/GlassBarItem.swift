// SPDX-License-Identifier: MIT

import SwiftUI

/// One icon button of a MorphingBar.
public struct GlassBarItem: Identifiable {
    /// Names the button. Keep it the same between updates.
    public let id: String
    /// Shown as the tooltip and read by VoiceOver.
    public let title: String
    /// The SF Symbol to draw.
    public let symbol: String
    /// False dims the button and stops its clicks.
    public let isEnabled: Bool
    /// Runs on a click.
    public let action: () -> Void
    /// A popover the item opens instead of acting at once (attached only while open).
    public var popover: GlassBarPopover?

    /// A button that runs `action`, or opens `popover` if there is one.
    public init(
        id: String, title: String, symbol: String, isEnabled: Bool = true, popover: GlassBarPopover? = nil,
        action: @escaping () -> Void = {}
    ) {
        self.id = id
        self.title = title
        self.symbol = symbol
        self.isEnabled = isEnabled
        self.popover = popover
        self.action = action
    }
}

/// A popover hanging from a bar item.
public struct GlassBarPopover {
    /// Whether the popover is open.
    public let isPresented: Binding<Bool>
    /// What the popover shows.
    public let content: AnyView

    /// A popover that is open while `isPresented` is true.
    public init<Content: View>(isPresented: Binding<Bool>, @ViewBuilder content: () -> Content) {
        self.isPresented = isPresented
        self.content = AnyView(content())
    }
}

/// Buttons that belong together; each group is one piece of glass.
public struct GlassBarGroup: Identifiable {
    /// Names the group. Keep it the same between updates.
    public let id: String
    /// The buttons, from left to right.
    public let items: [GlassBarItem]

    /// A group of `items` on one piece of glass.
    public init(id: String, items: [GlassBarItem]) {
        self.id = id
        self.items = items
    }
}
