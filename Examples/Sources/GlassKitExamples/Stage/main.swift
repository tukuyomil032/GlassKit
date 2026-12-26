// SPDX-License-Identifier: MIT

import AppKit

// Usage: GlassKitExamples <name> [--out <file without extension>]
// Shows an example; with --out it films it (.mov) or takes its picture (.png)
// behind the windows in use, without taking the focus, and quits.

let arguments = CommandLine.arguments
guard arguments.count > 1, let example = Example.all.first(where: { $0.name == arguments[1] }) else {
    for example in Example.all { print(example.name, example.duration == nil ? "still" : "film") }
    exit(arguments.count > 1 ? 2 : 0)
}
let out = arguments.firstIndex(of: "--out").flatMap { arguments.indices.contains($0 + 1) ? arguments[$0 + 1] : nil }

let app = NSApplication.shared
let delegate = Stage(example: example, out: out)
app.delegate = delegate
app.setActivationPolicy(out == nil ? .regular : .prohibited)
app.run()
