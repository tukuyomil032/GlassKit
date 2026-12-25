# GlassKit Playground

A macOS app that shows each GlassKit part on its own over a colorful backdrop, in English and Japanese. It is a package of its own that depends on the GlassKit in this checkout through `.package(path: "..")`.

## Build and run

Needs macOS 15 or later and Xcode 26 or later. From the repository root:

```sh
./run.sh
```

This builds in release mode, assembles `.build/GlassKit Playground.app`, and opens it. `./build.sh` only builds it.

Arguments choose what it opens with, which helps with screenshots and recordings:

```sh
./run.sh --part tearOff --language ja --light --fallback --autoplay 2
```

| Argument | Meaning |
| --- | --- |
| `--part <name>` | A case of `PlaygroundPart`, such as `glassMotion` or `breadcrumbs` |
| `--language en\|ja` | The language for this run only |
| `--light` | Light appearance |
| `--fallback` | The macOS 15 look |
| `--autoplay <count>` | Plays the part's motion that many times (Glass Motion, Tear-Off Button, Breadcrumbs) |

## Add a part

1. Add a case to `PlaygroundPart` with its symbol.
2. Add its view in `Samples/` and show it in `PlaygroundSample` (`PlaygroundWindow.swift`).
3. Add `part.<name>` and its other strings to both `en.lproj` and `ja.lproj`.

`swift test --package-path Playground` fails when a string is missing from either language or is no longer used.
