// SPDX-License-Identifier: MIT

import AppKit
import SwiftUI

/// The pointer in the films. The real one is never touched.
@MainActor
@Observable
final class Pointer {
    private var from: CGPoint
    private var to: CGPoint
    private var began = Date.distantPast
    private var duration = 0.0
    var isPressed = false
    /// What the pointer drags, drawn under it.
    var dragged: AnyView?

    init(at point: CGPoint) { (from, to) = (point, point) }

    func glide(to point: CGPoint, over seconds: Double) {
        from = position(at: .now)
        to = point
        began = .now
        duration = seconds
    }

    /// From the stage's top left corner; eases in and out.
    func position(at date: Date) -> CGPoint {
        guard duration > 0 else { return to }
        let x = min(max(date.timeIntervalSince(began) / duration, 0), 1)
        let eased = x * x * x * (x * (x * 6 - 15) + 10)
        return CGPoint(x: from.x + (to.x - from.x) * eased, y: from.y + (to.y - from.y) * eased)
    }
}

struct PointerView: View {
    let pointer: Pointer

    var body: some View {
        TimelineView(.animation) { context in
            let point = pointer.position(at: context.date)
            ZStack(alignment: .topLeading) {
                if let dragged = pointer.dragged {
                    dragged.fixedSize().frame(width: 0, height: 0).offset(x: point.x, y: point.y)
                        .transition(.opacity)
                }
                Image(nsImage: NSCursor.arrow.image)
                    .scaleEffect(pointer.isPressed ? 0.85 : 1, anchor: .topLeading)
                    .animation(.spring(duration: 0.18), value: pointer.isPressed)
                    .offset(x: point.x - NSCursor.arrow.hotSpot.x, y: point.y - NSCursor.arrow.hotSpot.y)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        }
    }
}
