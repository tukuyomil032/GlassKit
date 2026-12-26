# Good and bad

The mistakes that are easy to make with GlassKit, what they look like, and what to do instead. Each links to the guide with the details.

[Contents](README.md) · [日本語](ja/good-and-bad.md)

## Glass

| Do | Not | Because |
| --- | --- | --- |
| Use `glassButtonStyle()` or `glassPressSurface` for things people press | `glassSurface` behind a plain button | `glassSurface` only draws. The button works, but its glass does not answer. [More](guides/surfaces.md#give-buttons-a-surface-that-answers) |
| Put glass on the window's content | Glass on glass | Two layers make the edges unclear. [More](guides/surfaces.md#keep-glass-off-glass) |
| Add padding, then the surface | The surface, then padding | The glass is as big as the view it is put on, so padding added later is outside it. |
| Put something behind the glass | A flat white window | Glass takes its color from what is behind it. On plain white only a faint edge shows. |

## Bars

| Do | Not | Because |
| --- | --- | --- |
| List every id in `universe` | Only the ids shown now | A button missing from it has no glass on macOS 15 and with `.custom`. [More](guides/liquid-bar.md#list-every-id-in-universe) |
| Use fixed ids such as `"search"` | `UUID()`, an index or a counter | A new id is a new button: it fades in instead of moving. [More](guides/liquid-bar.md#keep-ids-the-same) |
| Give a bar room above and below | A clipped frame as high as the bar | A held button swells past the bar and is cut off. |
| Save a customized layout on `drop` | On `hover` | `hover` runs all through the drag, also when it ends elsewhere. [More](guides/customizing.md#save-on-drop-not-on-hover) |

## Controls and numbers

| Do | Not | Because |
| --- | --- | --- |
| Give fields a width | Let them fill a wide window | Fields take all the width there is. [More](guides/input.md#set-a-width) |
| Leave 46 points above a `GlassTearOff` | Put it at the top edge of a clipped view | The torn piece is drawn over what is above it. [More](guides/tear-off.md#leave-room-above-the-field) |
| Pass the whole path to a breadcrumb bar | Only the last folders | Steps are known by the path down to them. [More](guides/breadcrumbs.md#pass-the-whole-path) |
| Pass the number that is shown to `rollingNumber` | Another value | The digits roll only when the passed value changes. [More](guides/motion.md#match-the-value-and-the-text) |

## The app

| Do | Not | Because |
| --- | --- | --- |
| Read `glassAppearance.usesLiquidGlass` | `#available(macOS 26, *)` for the look | Only the first knows about a forced macOS 15 look. [More](guides/appearance.md#your-own-parts) |
| Look at every screen with `forcesFallback` | Check on macOS 26 only | macOS 15 draws other edges and shadows. [More](guides/appearance.md#see-the-macos-15-look) |
| Use the `Motion` animations | A duration of your own per screen | They match each other and follow Reduce Motion. [More](guides/motion.md#do-not-write-your-own-duration-for-one-screen) |
