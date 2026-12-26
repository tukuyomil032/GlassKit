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

    /// Runs `body` and returns how many menus opened, closing each. An open menu
    /// waits in a loop of its own, and ignores being closed as it opens on some
    /// systems, so a timer closes it until it is gone.
    static func menusOpened(by body: () async -> Void) async -> Int {
        final class Menus: @unchecked Sendable {
            var open: NSMenu?
            var count = 0
        }
        let menus = Menus()
        let center = NotificationCenter.default
        let observers = [
            center.addObserver(forName: NSMenu.didBeginTrackingNotification, object: nil, queue: nil) {
                menus.open = $0.object as? NSMenu
                menus.count += 1
            },
            center.addObserver(forName: NSMenu.didEndTrackingNotification, object: nil, queue: nil) { _ in
                menus.open = nil
            },
        ]
        let closing = Timer(timeInterval: 0.1, repeats: true) { _ in
            MainActor.assumeIsolated { menus.open?.cancelTracking() }
        }
        RunLoop.main.add(closing, forMode: .common)
        await body()
        closing.invalidate()
        observers.forEach(center.removeObserver)
        return menus.count
    }

    /// Runs `body`, then waits, in a run loop inside the one the tests run in.
    /// A posted event, or a menu that closes, stops the loop it happens in;
    /// without this one, that ends the whole test process, and with success.
    /// The loop starts from a run loop block, as one started from a task would
    /// hold up the main queue.
    private static func wait(_ seconds: TimeInterval, after body: @escaping @MainActor () -> Void = {}) async {
        await withCheckedContinuation { continuation in
            RunLoop.main.perform {
                RunLoop.main.perform { MainActor.assumeIsolated(body) }
                let end = Date(timeIntervalSinceNow: seconds)
                while end.timeIntervalSinceNow > 0 {
                    CFRunLoopRunInMode(.defaultMode, end.timeIntervalSinceNow, false)
                }
                continuation.resume()
            }
            // A block alone does not wake a loop that sleeps.
            CFRunLoopWakeUp(CFRunLoopGetMain())
        }
    }

    /// Clicks the middle of `content` once, then types into whatever took the focus.
    static func click(typing text: String? = nil, on content: some View) async {
        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 300, height: 100), styleMask: .borderless, backing: .buffered,
            defer: false)
        window.isReleasedWhenClosed = false
        window.contentView = NSHostingView(rootView: content.frame(width: 300, height: 100))
        window.orderFrontRegardless()
        defer { window.close() }
        await wait(0.2)
        func event(_ type: NSEvent.EventType) -> NSEvent? {
            NSEvent.mouseEvent(
                with: type, location: NSPoint(x: 150, y: 50), modifierFlags: [],
                timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: window.windowNumber, context: nil,
                eventNumber: 0, clickCount: 1, pressure: 1)
        }
        guard let down = event(.leftMouseDown), let up = event(.leftMouseUp) else { return }
        if text != nil {
            // A text field keeps the press until the app's queue has the mouse-up.
            await wait(0.16) {
                NSApplication.shared.postEvent(up, atStart: false)
                window.sendEvent(down)
            }
        } else {
            await wait(0.08) { window.sendEvent(down) }
            await wait(0.08) { window.sendEvent(up) }
        }
        for letter in text ?? "" {
            (window.firstResponder as? NSTextView)?.insertText(
                String(letter), replacementRange: NSRange(location: NSNotFound, length: 0))
            await wait(0.06)
        }
        await wait(0.4)
    }
}
