// SPDX-License-Identifier: MIT

import Foundation
import Testing

@testable import GlassKitPlayground

@MainActor
struct PlaygroundTextTests {
    private let english = PlaygroundStrings.table("en")
    private let japanese = PlaygroundStrings.table("ja")

    @Test func bothLanguagesHaveTheSameKeys() {
        #expect(!english.isEmpty)
        #expect(Set(english.keys).symmetricDifference(japanese.keys) == [])
        #expect(japanese.values.allSatisfy { !$0.isEmpty })
    }

    @Test func placeholdersMatch() {
        for (key, value) in english {
            #expect(value.components(separatedBy: "$@").count == japanese[key]?.components(separatedBy: "$@").count)
        }
    }

    /// Every `text("key")` in the sources is in the tables, and no key is
    /// unused. Keys built from a value count through their prefix.
    @Test func theSourcesAndTheTablesAgree() throws {
        let sources = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
            .appendingPathComponent("../../Sources/GlassKitPlayground").standardizedFileURL
        let files = try #require(FileManager.default.enumerator(at: sources, includingPropertiesForKeys: nil))
        var code = ""
        for case let file as URL in files where file.pathExtension == "swift" {
            code += try String(contentsOf: file, encoding: .utf8)
        }
        let literals = Set(code.matches(of: /"([a-z][A-Za-z]*(?:\.[A-Za-z]+)+)"/).map { String($0.1) })
        let used = Set(code.matches(of: /text\("([A-Za-z.]+)"/).map { String($0.1) })
        #expect(used.subtracting(english.keys) == [])
        let prefixes = Set(code.matches(of: /text\("([a-z][A-Za-z]*\.)\\\(/).map { String($0.1) })
            .union([PressVariant.group, MeltVariant.group, CrumbLookVariant.group].map { $0 + "." })
        let unused = english.keys.filter { key in
            !literals.contains(key) && !used.contains(key) && !prefixes.contains { key.hasPrefix($0) }
        }
        #expect(unused == [])
    }

    @Test func builtKeysAreInTheTables() {
        var keys = PlaygroundPart.allCases.map { "part.\($0.rawValue)" }
        keys += MorphingBarSample.Selection.allCases.map { "selection.\($0.rawValue)" }
        keys += ChoiceSample.categories.map { "category.\($0)" } + ChoiceSample.sorts.map { "sort.\($0)" }
        for (group, names) in [
            (PressVariant.group, PressVariant.allCases.map(\.rawValue)),
            (MeltVariant.group, MeltVariant.allCases.map(\.rawValue)),
            (CrumbLookVariant.group, CrumbLookVariant.allCases.map(\.rawValue)),
        ] {
            keys += names.flatMap { ["\(group).\($0)", "\(group).\($0).summary"] }
        }
        #expect(keys.filter { english[$0] == nil } == [])
    }

    @Test func switchingTheLanguageChangesTheText() {
        let strings = PlaygroundStrings()
        strings.use(.ja, remembers: false)
        #expect(strings.string("part.buttons") == "ボタン")
        strings.use(.en, remembers: false)
        #expect(strings.string("part.buttons") == "Buttons")
        #expect(strings.string("no.such.key") == "no.such.key")
    }

    @Test func theSystemLanguageFallsBackToEnglish() {
        #expect(PlaygroundLanguage.system.code(preferred: ["ja-JP"]) == "ja")
        #expect(PlaygroundLanguage.system.code(preferred: ["fr-FR"]) == "en")
        #expect(PlaygroundLanguage.ja.code(preferred: ["en-US"]) == "ja")
    }
}
