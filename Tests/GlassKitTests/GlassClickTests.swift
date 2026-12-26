// SPDX-License-Identifier: MIT

import AppKit
import SwiftUI
import Testing

/// Tests that click in a real window with mouse events. One at a time: an open
/// menu runs its own event loop, which would swallow another test's click.
@MainActor
@Suite(.serialized)
struct GlassClickTests {
    @MainActor final class Counter {
        var value = 0
    }

    /// The menu on screen, which a click closes again.
    static var openMenu: NSMenu?

    /// Clicks the middle of `content` once, then types into whatever took the focus.
    static func click(typing text: String? = nil, on content: some View) async {
        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 300, height: 100), styleMask: .borderless, backing: .buffered,
            defer: false)
        window.isReleasedWhenClosed = false
        window.contentView = NSHostingView(rootView: content.frame(width: 300, height: 100))
        window.orderFrontRegardless()
        defer { window.close() }
        try? await Task.sleep(for: .milliseconds(200))
        // An open menu waits in a loop of its own, inside the event that opened
        // it. Closing it as it opens is too early on some systems.
        let closesMenus = Timer(timeInterval: 0.1, repeats: true) { _ in
            MainActor.assumeIsolated { openMenu?.cancelTracking() }
        }
        RunLoop.main.add(closesMenus, forMode: .common)
        defer { closesMenus.invalidate() }
        for type in [NSEvent.EventType.leftMouseDown, .leftMouseUp] {
            guard
                let event = NSEvent.mouseEvent(
                    with: type, location: NSPoint(x: 150, y: 50), modifierFlags: [],
                    timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: window.windowNumber, context: nil,
                    eventNumber: 0, clickCount: 1, pressure: 1)
            else { continue }
            window.sendEvent(event)
            try? await Task.sleep(for: .milliseconds(80))
        }
        for letter in text ?? "" {
            (window.firstResponder as? NSTextView)?.insertText(
                String(letter), replacementRange: NSRange(location: NSNotFound, length: 0))
            try? await Task.sleep(for: .milliseconds(60))
        }
        try? await Task.sleep(for: .milliseconds(400))
    }
}
