// SPDX-License-Identifier: MIT

/// What the window opens with, from the command line, for screenshots and
/// recordings: `--part tearOff --language ja --light --fallback --autoplay 2`.
struct PlaygroundOptions: Equatable {
    var part: PlaygroundPart?
    var language: PlaygroundLanguage?
    var isLight = false
    var forcesFallback = false
    /// How many times the part's autoplay runs after opening.
    var autoplayRepeats = 0

    init(arguments: [String] = []) {
        func value(after flag: String) -> String? {
            guard let index = arguments.firstIndex(of: flag), arguments.indices.contains(index + 1) else { return nil }
            return arguments[index + 1]
        }
        part = value(after: "--part").flatMap(PlaygroundPart.init(rawValue:))
        language = value(after: "--language").flatMap(PlaygroundLanguage.init(rawValue:))
        isLight = arguments.contains("--light")
        forcesFallback = arguments.contains("--fallback")
        autoplayRepeats = value(after: "--autoplay").flatMap(Int.init) ?? 0
    }
}
