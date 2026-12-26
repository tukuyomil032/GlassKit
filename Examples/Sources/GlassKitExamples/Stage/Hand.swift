// SPDX-License-Identifier: MIT

import AppKit
import SwiftUI

/// Moves the pointer and presses what is under it, with mouse events sent to
/// this app's own windows only.
@MainActor
final class Hand {
    private let window: NSWindow
    private let stage: NSRect
    private let pointer: Pointer
    private var missing: [String] = []
    private var openedMenu: NSMenu?

    init(window: NSWindow, stage: NSRect, pointer: Pointer) {
        (self.window, self.stage, self.pointer) = (window, stage, pointer)
    }

    var report: String { missing.isEmpty ? "" : " MISSING: \(missing.joined(separator: ", "))" }

    func wait(_ seconds: Double) async { try? await Task.sleep(for: .seconds(seconds)) }

    func glide(to point: CGPoint, over seconds: Double = 0.5) async {
        pointer.glide(to: point, over: seconds)
        await wait(seconds + 0.03)
    }

    /// Moves off to the lower part of the stage.
    func rest(over seconds: Double = 0.5) async {
        await glide(to: CGPoint(x: stage.width * 0.5, y: stage.height + 30), over: seconds)
    }

    /// Glides to the element called `title` and clicks it.
    func click(_ title: String, over seconds: Double = 0.5) async {
        guard let (point, target) = await find(title) else { return }
        await glide(to: point, over: seconds)
        press(.leftMouseDown, in: target)
        await wait(0.12)
        press(.leftMouseUp, in: target)
        await wait(0.05)
    }

    /// Presses the element called `title`, pulls it by `offset`, and lets go.
    func pull(_ title: String, by offset: CGSize, hold: Double = 0.45) async {
        guard let (point, target) = await find(title) else { return }
        await glide(to: point)
        press(.leftMouseDown, in: target)
        await wait(0.2)
        pointer.glide(to: CGPoint(x: point.x + offset.width, y: point.y + offset.height), over: 0.5)
        for _ in 0..<32 {
            press(.leftMouseDragged, in: target)
            await wait(1 / 60)
        }
        await wait(hold)
        press(.leftMouseUp, in: target)
    }

    /// Opens the menu called `title`, moves over it and chooses `item`.
    func choose(_ item: Int, inMenu title: String, stay: Double = 1.1) async {
        guard let (point, target) = await find(title) else { return }
        await glide(to: point)
        openedMenu = nil
        let observer = NotificationCenter.default.addObserver(
            forName: NSMenu.didBeginTrackingNotification, object: nil, queue: nil
        ) { note in
            nonisolated(unsafe) let menu = note.object as? NSMenu
            MainActor.assumeIsolated { self.openedMenu = menu }
        }
        defer { NotificationCenter.default.removeObserver(observer) }
        // An open menu runs its own event loop inside this event. Sent from the
        // run loop, not from a task, it leaves the main queue free to go on.
        RunLoop.main.perform(inModes: [.common]) {
            MainActor.assumeIsolated { self.press(.leftMouseDown, in: target) }
        }
        await wait(0.3)
        pointer.isPressed = false
        guard let menu = openedMenu else { return missing.append("menu \(title)") }
        await glide(to: CGPoint(x: point.x + 34, y: point.y + 34 + CGFloat(item) * 24), over: 0.45)
        await wait(stay)
        menu.cancelTrackingWithoutAnimation()
        menu.performActionForItem(at: item)
        // The menu kept the mouse-up; without one SwiftUI ignores the next click.
        press(.leftMouseUp, in: target)
        await wait(0.1)
    }

    /// Glides to the text field called `title` and puts the cursor in it.
    func focus(_ title: String) async {
        guard let (point, target) = await find(title) else { return }
        await glide(to: point)
        // A text field keeps the press until the app's queue has the mouse-up.
        if let up = event(.leftMouseUp, in: target) { NSApp.postEvent(up, atStart: false) }
        press(.leftMouseDown, in: target)
        pointer.isPressed = false
        await wait(0.2)
    }

    /// Drags `text` from the element called `title` over the places in `stops`
    /// and drops it on the last one, showing `image` under the pointer. Goes
    /// through the views' own drop handling, without a real drag.
    func drag(
        _ title: String, as text: String, over stops: [(title: String, offset: CGFloat)], image: some View,
        each step: @escaping @MainActor () -> Void = {}
    ) async {
        guard let (start, target) = await find(title), let content = target.contentView else { return }
        await glide(to: start)
        pointer.isPressed = true
        await wait(0.2)
        pointer.dragged = AnyView(image)
        let drag = StageDrag(text: text, window: target)
        var current: NSView?
        func follow() {
            step()
            let point = pointer.position(at: .now)
            drag.draggingLocation = target.convertPoint(
                fromScreen: NSPoint(x: stage.minX + point.x, y: stage.maxY - point.y))
            let next = destination(at: drag.draggingLocation, in: content)
            if next !== current {
                current?.draggingExited(drag)
                _ = next?.draggingEntered(drag)
                current = next
            } else {
                _ = next?.draggingUpdated(drag)
            }
        }
        for stop in stops {
            guard let (point, _) = await find(stop.title) else { continue }
            pointer.glide(to: CGPoint(x: point.x + stop.offset, y: point.y), over: 0.7)
            for _ in 0..<75 {
                follow()
                await wait(1 / 60)
            }
        }
        pointer.isPressed = false
        pointer.dragged = nil
        if let current, current.prepareForDragOperation(drag), current.performDragOperation(drag) {
            current.concludeDragOperation(drag)
        }
        await wait(0.1)
    }

    /// The deepest view at `point` that takes drops.
    private func destination(at point: NSPoint, in view: NSView) -> NSView? {
        guard view.bounds.contains(view.convert(point, from: nil)) else { return nil }
        for child in view.subviews.reversed() {
            if let found = destination(at: point, in: child) { return found }
        }
        return view.registeredDraggedTypes.isEmpty ? nil : view
    }

    /// Types into whatever has the focus.
    func type(_ text: String) async {
        for letter in text {
            guard let editor = window.firstResponder as? NSTextView else { return missing.append("text field") }
            editor.insertText(String(letter), replacementRange: NSRange(location: NSNotFound, length: 0))
            await wait(0.12)
        }
    }

    /// Presses Return in the field with the focus.
    func pressReturn() { window.firstResponder?.doCommand(by: #selector(NSResponder.insertNewline(_:))) }

    private func press(_ type: NSEvent.EventType, in window: NSWindow) {
        pointer.isPressed = type != .leftMouseUp
        if let event = event(type, in: window) { window.sendEvent(event) }
    }

    private func event(_ type: NSEvent.EventType, in window: NSWindow) -> NSEvent? {
        let point = pointer.position(at: .now)
        let screen = NSPoint(x: stage.minX + point.x, y: stage.maxY - point.y)
        return NSEvent.mouseEvent(
            with: type, location: window.convertPoint(fromScreen: screen), modifierFlags: [],
            timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: window.windowNumber, context: nil,
            eventNumber: 0, clickCount: 1, pressure: type == .leftMouseUp ? 0 : 1)
    }

    // MARK: Finding things

    /// The element called `title`, waiting a moment for one that has just appeared.
    private func find(_ title: String) async -> (CGPoint, NSWindow)? {
        for _ in 0..<15 {
            for candidate in (window.childWindows ?? []).filter(\.isVisible) + [window] {
                if let point = place(of: title, in: candidate) { return (point, candidate) }
            }
            await wait(0.05)
        }
        missing.append(title)
        return nil
    }

    private func place(of title: String, in window: NSWindow) -> CGPoint? {
        var queue: [NSObject] = [window]
        while !queue.isEmpty {
            let element = queue.removeFirst()
            if ["Label", "Title", "Value", "Help", "PlaceholderValue"].contains(where: {
                let text = ask($0, element)
                return (text as? NSAttributedString)?.string ?? text as? String == title
            }),
                let frame = (ask("Frame", element) as? NSValue)?.rectValue, frame.width > 0
            {
                return CGPoint(x: frame.midX - stage.minX, y: stage.maxY - frame.midY)
            }
            queue += (ask("Children", element) as? [Any] ?? []).compactMap { $0 as? NSObject }
        }
        return nil
    }

    /// SwiftUI's accessibility nodes answer these without conforming to the protocol in Swift.
    private func ask(_ name: String, _ element: NSObject) -> Any? {
        let key = "accessibility" + name
        return element.responds(to: NSSelectorFromString(key)) ? element.value(forKey: key) : nil
    }
}
