// SPDX-License-Identifier: MIT

import Testing

@testable import GlassKitPlayground

@MainActor
struct PlaygroundOptionsTests {
    @Test func readsTheCommandLine() {
        let options = PlaygroundOptions(arguments: [
            "app", "--part", "tearOff", "--language", "ja", "--light", "--fallback", "--autoplay", "2",
        ])
        #expect(options.part == .tearOff)
        #expect(options.language == .ja)
        #expect(options.isLight && options.forcesFallback)
        #expect(options.autoplayRepeats == 2)
    }

    @Test func ignoresWhatItDoesNotKnow() {
        let options = PlaygroundOptions(arguments: ["app", "--part", "nothing", "--autoplay"])
        #expect(options == PlaygroundOptions())
    }

    @Test func theStateStartsFromTheOptions() {
        var options = PlaygroundOptions()
        #expect(PlaygroundState(options: options).autoplayRun == 0)
        #expect(PlaygroundState(options: options).isDark)
        options.part = .numbers
        options.isLight = true
        options.autoplayRepeats = 3
        let state = PlaygroundState(options: options)
        #expect(state.part == .numbers && !state.isDark)
        #expect(state.autoplayRun == 1 && state.autoplayRepeats == 3)
    }
}
