// SPDX-License-Identifier: MIT

import AppKit

/// What a view is told about a drag, without one going on: a real drag needs
/// the real pointer.
final class StageDrag: NSObject, NSDraggingInfo {
    let draggingDestinationWindow: NSWindow?
    let draggingPasteboard: NSPasteboard
    var draggingLocation = NSPoint.zero
    let draggingSourceOperationMask: NSDragOperation = [.copy, .move, .generic]
    let draggingSequenceNumber = Int.random(in: 1...100_000)
    let draggingSource: Any? = nil
    let draggedImage: NSImage? = nil
    var draggedImageLocation: NSPoint { draggingLocation }
    var draggingFormation = NSDraggingFormation.none
    var animatesToDestination = false
    var numberOfValidItemsForDrop = 1
    let springLoadingHighlight = NSSpringLoadingHighlight.none

    @MainActor init(text: String, window: NSWindow) {
        draggingDestinationWindow = window
        draggingPasteboard = NSPasteboard(name: NSPasteboard.Name("GlassKitExamples.\(UUID().uuidString)"))
        super.init()
        draggingPasteboard.clearContents()
        draggingPasteboard.setString(text, forType: .string)
    }

    func slideDraggedImage(to screenPoint: NSPoint) {}
    func resetSpringLoading() {}
    func enumerateDraggingItems(
        options: NSDraggingItemEnumerationOptions, for view: NSView?, classes: [AnyClass],
        searchOptions: [NSPasteboard.ReadingOptionKey: Any],
        using block: @escaping (NSDraggingItem, Int, UnsafeMutablePointer<ObjCBool>) -> Void
    ) {}
}
