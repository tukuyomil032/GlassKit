// SPDX-License-Identifier: MIT

import SwiftUI
import Testing

@testable import GlassKit

struct GlassTiltTests {
    private let size = CGSize(width: 200, height: 100)

    @Test func theCenterLiesFlat() {
        let pose = GlassTiltPose(pointer: CGPoint(x: 100, y: 50), in: size)
        #expect(pose == .flat)
        #expect(pose.light == .center && pose.shade == .center)
    }

    @Test func theLightIsAcrossFromThePointer() {
        let pose = GlassTiltPose(pointer: .zero, in: size)
        #expect(pose == GlassTiltPose(horizontal: -1, vertical: -1))
        #expect(pose.light == .bottomTrailing)
        #expect(pose.shade == .topLeading)
    }

    @Test func aPointerPastTheEdgeTiltsNoFurther() {
        let pose = GlassTiltPose(pointer: CGPoint(x: 900, y: -40), in: size)
        #expect(pose == GlassTiltPose(horizontal: 1, vertical: -1))
    }

    @Test func aCardWithoutASizeLiesFlat() {
        #expect(GlassTiltPose(pointer: CGPoint(x: 5, y: 5), in: .zero) == .flat)
    }
}

extension GlassClickTests {
    /// The drawn light and the turn must not take the clicks of a card's buttons.
    @MainActor
    struct GlassTiltClickTests {
        @Test(arguments: [nil, UnitPoint(x: 0.9, y: 0.9)]) func aButtonOnATiltedCardActs(pointer: UnitPoint?) async {
            let counter = Counter()
            await GlassClickTests.click(
                // Plain: macOS 15's bordered button waits for the mouse-up in a loop of
                // its own, which the click helper cannot end.
                on: Button("Install") { counter.value += 1 }
                    .buttonStyle(.plain)
                    .padding(30)
                    .glassTilt(in: RoundedRectangle(cornerRadius: 12), isSelected: true)
                    .environment(\.glassScriptedPointer, pointer))
            #expect(counter.value == 1)
        }
    }
}
