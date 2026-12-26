# How it works

What GlassKit does behind its views. You do not need this to use it, but it helps when something looks different from what you expect, or when you change the package.

[Contents](README.md) · [日本語](ja/how-it-works.md)

## Two looks from one modifier

Every part draws its glass through [`glassSurface`](guides/surfaces.md), so there is one place that decides:

- On macOS 26 it calls SwiftUI's `glassEffect`.
- On macOS 15, or with `forcesFallback`, it draws `.regularMaterial`, a thin white edge and a soft shadow.

The question is always `GlassAppearance.usesLiquidGlass`. That is why forcing the fallback changes every part at once.

## How pieces melt

SwiftUI's `GlassEffectContainer` melts nearby glass on macOS 26. It does not exist on macOS 15, and there is no control over the neck between two pieces. `GlassLiquidBar` and `GlassTearOff` can therefore draw the melting themselves (`glassMeltStyle` `.custom`):

```mermaid
flowchart LR
    A[A white capsule per button] --> B[Blur by 7 points]
    B --> C[Keep only what is at least half opaque]
    C --> D[Use the result as the mask of one sheet of glass]
```

Where two blurred capsules come close, their soft edges add up to more than half, and a neck appears between them. As they move apart, the neck gets thinner and tears. `GlassTuning.meltRadius` is the blur.

Buttons in one group overlap by 45% of the bar's height at each side, so they always look like one capsule.

### Why the bar needs `universe`

SwiftUI animates the capsules as one list of numbers, four for each button. For that the list must keep its length and order. `universe` fixes both: a button that is not shown stays in the list with no size, at the end of its left neighbor. When it comes back, it grows out of that neighbor. A button that is not in `universe` has no capsule, and so no glass.

With `.system` on macOS 26, each group is a piece of glass of its own in a `GlassEffectContainer`, and SwiftUI does the melting.

## How a press stretches

On macOS, Liquid Glass hardly moves under a pointer. GlassKit adds the motion that iOS shows under a finger.

1. The glass is drawn behind the contents. It grows by padding, and the same amount of negative padding follows, so the layout never changes and neighbors stay where they are.
2. A piece narrower than 70 points swells to 1.22 times its size. A wider one, and any piece of a bar with the `.system` look, grows by 3 points at each side.
3. A pull stretches the piece toward the pointer like a rubber band: quickly at first, then less and less, up to 16% of its height.
4. The sides stop 5 points out, so a piece stays 3 points clear of the next group.
5. On release a loose spring takes it a little below its size before it settles.

[`GlassStretchShape`](api/surfaces.md#glassstretchshape) does this calculation, without any view.

A pull-down menu takes the mouse-up for itself, so a press gesture would never end. GlassKit ends the press when the menu closes.

## How a bar changes

When a bar gets or loses buttons, three things run together:

- The glass flows into its new shape with a spring that goes slightly too far and comes back.
- The contents blur to 9 points in 0.09 seconds and clear in 0.16, which hides the moment one icon replaces another.
- New buttons fade in, and old ones out.

While a bar is customized there is no blur. Only the dropped button clears out of a slight one, so it is easy to see where it went.

## How a drag is followed

macOS does not tell the view a drag started from when the drag ends, unless it ends on a drop target. `GlassBarDrag` checks every 0.05 seconds whether the mouse button is still down, then waits 0.4 seconds for a drop that may still arrive. That is why there is one shared drag, and why `GlassBarDrag.shared.end()` belongs in every drop you handle yourself.

## Where the numbers come from

The press values were read frame by frame from a 60 fps recording of a toolbar on iOS 26. Toolbar sizes were measured on the Finder of macOS 26. All of them are in [`GlassTuning`](api/appearance.md#glasstuning) with a note on what each one changes.

The springs, at normal speed:

| Motion | Response | Damping | Seen in |
| --- | --- | --- | --- |
| Press | 0.20 s | 0.72 | Swelling |
| Release | 0.38 s | 0.48 | Going back, with one dip |
| Slide | 0.34 s | 0.82 | The thumb of a segmented picker |
| Liquid | 0.36 s | 0.68 | Bars, tearing off |
| Morph | 0.42 s | 0.78 | `MorphingBar`, breadcrumbs |

With Reduce Motion there are no springs: changes happen at once.
