// SPDX-License-Identifier: MIT

import AppKit
import GlassKit
import SwiftUI

/// A window that draws as the active one without taking the focus, and keeps
/// drawing while other windows cover it. AppKit asks the private methods which
/// look to draw; this app is never shipped.
final class StageWindow: NSWindow {
    override var occlusionState: NSWindow.OcclusionState { .visible }
    override var isKeyWindow: Bool { true }
    override var isMainWindow: Bool { true }
    @objc(_hasActiveAppearance) func stageHasActiveAppearance() -> Bool { true }
    @objc(_hasActiveAppearanceIgnoringKeyFocus) func stageHasActiveAppearanceIgnoringKeyFocus() -> Bool { true }
    @objc(_hasKeyAppearance) func stageHasKeyAppearance() -> Bool { true }
    @objc(_hasMainAppearance) func stageHasMainAppearance() -> Bool { true }
}

/// Shows one example, or films it.
@MainActor
final class Stage: NSObject, NSApplicationDelegate {
    private let example: Example
    private let out: String?
    private var windows: [NSWindow] = []

    init(example: Example, out: String?) {
        self.example = example
        self.out = out
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        Task {
            do {
                guard let out else { return show() }
                print(try await film(to: out))
                exit(0)
            } catch {
                print("failed: \(error)")
                exit(1)
            }
        }
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { true }

    private var root: some View {
        example.view
            .frame(width: example.size.width, height: example.size.height)
            .background { StageBackdrop() }
            // Apple's own glass, as docs/ says; an example that sets its own wins.
            .environment(\.glassMeltStyle, .system)
            .environment(\.controlActiveState, .key)
            .environment(\.locale, Locale(identifier: "en"))
            .preferredColorScheme(.light)
    }

    private func show() {
        let window = NSWindow(contentViewController: NSHostingController(rootView: root))
        window.styleMask.remove(.resizable)
        window.title = example.name
        window.center()
        window.makeKeyAndOrderFront(nil)
        windows = [window]
    }

    private func film(to out: String) async throws -> String {
        guard let screen = NSScreen.main else { throw CocoaError(.featureUnsupported) }
        let frame = NSRect(
            x: (screen.frame.midX - example.size.width / 2).rounded(),
            y: (screen.frame.midY - example.size.height / 2).rounded(),
            width: example.size.width, height: example.size.height)
        // Below ordinary windows, so filming does not get in the way.
        let level = NSWindow.Level.normal.rawValue - 20
        let window = makeWindow(frame, level: level)
        window.contentView = NSHostingView(rootView: root)

        let pointer = Pointer(at: CGPoint(x: example.size.width * 0.5, y: example.size.height + 30))
        let overlay = makeWindow(frame, level: NSWindow.Level.popUpMenu.rawValue + 1)
        overlay.isOpaque = false
        overlay.backgroundColor = .clear
        overlay.ignoresMouseEvents = true
        overlay.contentView = NSHostingView(rootView: PointerView(pointer: pointer))

        window.orderFrontRegardless()
        overlay.orderFrontRegardless()
        // SwiftUI builds its accessibility tree, used to find the buttons, only once asked.
        NSApp.perform(
            NSSelectorFromString("accessibilitySetValue:forAttribute:"), with: true as NSNumber,
            with: "AXEnhancedUserInterface")
        try await Task.sleep(for: .seconds(1))

        let hand = Hand(window: window, stage: frame, pointer: pointer)
        let recorder = Recorder(region: frame, screen: screen)
        guard let duration = example.duration else {
            await example.play(hand)
            try await Task.sleep(for: .seconds(0.8))
            try await recorder.picture(to: URL(fileURLWithPath: out + ".png"))
            return "\(example.name): picture\(hand.report)"
        }
        try await recorder.start(URL(fileURLWithPath: out + ".mov"))
        try await Task.sleep(for: .seconds(0.4))
        recorder.mark()
        let play = Task { await example.play(hand) }
        try await Task.sleep(for: .seconds(duration))
        play.cancel()
        return "\(example.name): \(try await recorder.finish(seconds: duration))\(hand.report)"
    }

    private func makeWindow(_ frame: NSRect, level: Int) -> StageWindow {
        let window = StageWindow(contentRect: frame, styleMask: .borderless, backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        window.hasShadow = false
        window.level = NSWindow.Level(rawValue: level)
        window.collectionBehavior = [.stationary, .ignoresCycle]
        windows.append(window)
        return window
    }
}

/// Soft colors for the glass to pick up, light enough for dark labels.
struct StageBackdrop: View {
    var body: some View {
        MeshGradient(
            width: 3, height: 3,
            points: [
                [0, 0], [0.5, 0], [1, 0], [0, 0.5], [0.45, 0.55], [1, 0.5], [0, 1], [0.55, 1], [1, 1],
            ],
            colors: [
                Color(red: 0.62, green: 0.78, blue: 0.99), Color(red: 0.71, green: 0.75, blue: 1),
                Color(red: 0.87, green: 0.74, blue: 0.99),
                Color(red: 0.55, green: 0.85, blue: 0.95), Color(red: 0.76, green: 0.8, blue: 0.99),
                Color(red: 0.98, green: 0.74, blue: 0.86),
                Color(red: 0.6, green: 0.9, blue: 0.85), Color(red: 0.83, green: 0.84, blue: 0.98),
                Color(red: 1, green: 0.82, blue: 0.74),
            ]
        )
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }
}
