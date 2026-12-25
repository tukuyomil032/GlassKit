// SPDX-License-Identifier: MIT

import Foundation
import Observation

/// The Playground's language, switched while it runs.
enum PlaygroundLanguage: String, CaseIterable, Identifiable {
    case system, en, ja

    static let supported = ["en", "ja"]

    var id: Self { self }

    /// The string table to read: the Mac's preferred one for `.system`.
    func code(preferred: [String] = Locale.preferredLanguages) -> String {
        guard self == .system else { return rawValue }
        return Bundle.preferredLocalizations(from: Self.supported, forPreferences: preferred).first ?? "en"
    }

    /// Languages are listed by their own names, whatever the current one is.
    @MainActor var title: String {
        switch self {
        case .system: text("language.system")
        case .en: "English"
        case .ja: "日本語"
        }
    }
}

/// The current string table. Views that call `text` read it, so all of them
/// redraw when the language changes.
@MainActor
@Observable
final class PlaygroundStrings {
    static let shared = PlaygroundStrings()
    private static let key = "playground.language"

    private(set) var language: PlaygroundLanguage
    private var table: [String: String]

    init() {
        let saved = UserDefaults.standard.string(forKey: Self.key).flatMap(PlaygroundLanguage.init(rawValue:))
        let current = saved ?? .system
        language = current
        table = Self.table(current.code())
    }

    /// `remembers` is false for a language given on the command line.
    func use(_ language: PlaygroundLanguage, remembers: Bool = true) {
        self.language = language
        table = Self.table(language.code())
        if remembers { UserDefaults.standard.set(language.rawValue, forKey: Self.key) }
    }

    func string(_ key: String) -> String { table[key] ?? key }

    static func table(_ code: String) -> [String: String] {
        guard
            let url = PlaygroundResources.bundle?.url(
                forResource: "Localizable", withExtension: "strings", subdirectory: nil, localization: code),
            let table = NSDictionary(contentsOf: url) as? [String: String]
        else { return [:] }
        return table
    }
}

/// The text for `key` in the current language; `%@` places take `arguments`.
@MainActor
func text(_ key: String, _ arguments: any CVarArg...) -> String {
    let format = PlaygroundStrings.shared.string(key)
    return arguments.isEmpty ? format : String(format: format, arguments: arguments)
}

/// The bundle sits in the app's Contents/Resources, or next to the executable
/// under `swift run` and `swift test`.
enum PlaygroundResources {
    private final class Token {}

    static let bundle: Bundle? = {
        let code = Bundle(for: Token.self)
        let folders = [
            Bundle.main.resourceURL, Bundle.main.executableURL?.deletingLastPathComponent(),
            code.bundleURL.deletingLastPathComponent(),
        ]
        return folders.compactMap { $0 }.lazy
            .compactMap { Bundle(url: $0.appendingPathComponent("GlassKitPlayground_GlassKitPlayground.bundle")) }
            .first
    }()
}
