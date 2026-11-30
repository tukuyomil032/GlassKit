// SPDX-License-Identifier: MIT

import CoreGraphics
import Testing

@testable import GlassKit

@MainActor
struct GlassPressTests {
    @Test func pressStylesExposeAllSupportedModes() {
        #expect(GlassPressStyle.allCases == [.system, .spring])
    }

    @Test func sidewaysLimitsUseTheTuningReach() {
        let limits = GlassStretchLimits.sideways
        #expect(limits.leading == GlassTuning.sideReach)
        #expect(limits.trailing == GlassTuning.sideReach)
        #expect(limits.top == .infinity)
        #expect(limits.bottom == .infinity)
    }
}
