# For AI agents

Rules and prompts for coding agents such as Claude Code and Codex. Paste the rules into your project once; then short prompts are enough.

[Contents](README.md) · [日本語](ja/ai-agents.md)

## Rules to paste

Put this into `CLAUDE.md`, `AGENTS.md` or the file your agent reads.

```markdown
## GlassKit

This app uses GlassKit (https://github.com/tukuyomil032/GlassKit) for glass controls on macOS 15 and later.
Read https://github.com/tukuyomil032/GlassKit/blob/main/docs/README.md before using a part for the first time,
and check signatures in docs/api. Do not guess parameter names.

- Buttons: `.glassButtonStyle()`, and `prominent: true` for the one main action.
- Own shapes that are pressed: `.glassPressSurface(shape)`. `.glassSurface(shape)` is for things that are not pressed.
- Do not call `glassEffect` directly and do not add `#available(macOS 26, *)` for the look. GlassKit falls back itself.
- Never put glass on glass.
- `GlassLiquidBar`: list every id the bar can ever show in `universe`; ids are fixed strings.
- Set `.environment(\.glassMeltStyle, .system)` once, near the top of the window.
- Animations: `Motion.standard`, `.snappy`, `.spring`, `.value`. No durations of your own.
- Every icon-only button has a `help` or `title`.
- Check each screen also with `.environment(\.glassAppearance, GlassAppearance(forcesFallback: true))`.
```

## Which part to use

| Need | Part |
| --- | --- |
| Toolbar with menus, a search field or customizing | `GlassLiquidBar` |
| A few groups of icon buttons | `MorphingBar` |
| Two to five options, always in view | `GlassSegmentedPicker` |
| More options, or little room | `GlassChoiceButton` |
| Search, text | `GlassSearchField`, `GlassTextField` |
| A path | `GlassBreadcrumbBar` |
| A number that changes | `rollingNumber`, `RollingPercent` |
| A drop target | `glassDropDent` |

## Prompts

Replace the parts in angle brackets.

### Add GlassKit to an app

```text
Add the Swift package https://github.com/tukuyomil032/GlassKit.git (from 0.2.0) to this app.
Read docs/getting-started.md and docs/good-and-bad.md in that repository first.
Then restyle <the settings window>: buttons, pickers and text fields use GlassKit, everything else stays as it is.
Do not change what the controls do. Build the app and fix every warning you caused.
```

Check: the app builds, every control still works, and the window looks right with the fallback forced.

### Build a toolbar

```text
Build a toolbar for <the document window> with GlassLiquidBar. Read docs/guides/liquid-bar.md of GlassKit first.
Groups: <back and forward> | <share> | <search>.
Clicking search turns the bar into a search field with a button to go back.
Keep the ids fixed and list all of them in universe.
```

Check: every button has glass with `.glassMeltStyle` set to `.custom`, and opening the search moves the glass instead of swapping it.

### Let people rearrange it

```text
Make <the toolbar> customizable as in docs/guides/customizing.md of GlassKit.
Keep the layout in <UserDefaults> and save it only on drop. Add a palette with the unused buttons
and a button that restores the default layout. Write tests for the function that moves a button.
```

Check: a drag let go outside the bar changes nothing, and the layout is there after a restart.

### Replace hand-made glass

```text
Find every use of glassEffect, GlassEffectContainer and #available(macOS 26, *) in this project that is there for the look.
Replace them with GlassKit as described in docs/guides/surfaces.md. List each place you changed, and each you left and why.
```

Check: search the project for `glassEffect`. What is left is on the agent's list.

### Make motion consistent

```text
Replace the animation durations in <the Sources folder> with GlassKit's Motion animations and transitions,
using the tables in docs/guides/motion.md. Numbers that change on screen get rollingNumber or rollingText.
Do not add animation where there was none.
```

Check: turn on Reduce Motion in System Settings. Nothing slides or grows any more.

### Ask for a review

```text
Compare <this screen> with docs/good-and-bad.md of GlassKit. For each row say whether the screen follows it,
with the file and line. Do not change anything yet.
```
