# WD1 screenshots: the Brainwave look ("Deck med djup")

Taken on the Mac mini (macOS 27.2.1, a 1x display, so the images are 420 points
wide at 1 pixel per point) on 2026-11-28, with `screencapture -o -l <window>`
of the panel window. "before" is the build of `ddb6d78`, "after" is the
branch `wd1-deck-look`. Both show the same content: one pinned clip (written to
`Pinned.plist` before launch), then a text, an image (`docs/icon.png`), a file
(`/System/Applications/Calculator.app`) and a URL put on the clipboard by a
helper. The panel was opened with ⌃⌥⌘V and driven with synthetic key and
pointer events.

| File | What |
|---|---|
| before-clipboard.png / after-clipboard.png | Clipboard: pinned clip, URL, file, image, text. The first row is selected. |
| before-hover-select.png / after-hover-select.png | Row 2 selected with ↓, the pointer over the image row. "before" shows no hover (see below). |
| after-icons-rest.png | The capture icons, pointer elsewhere: the quiet "SCREEN CAPTURE" label. |
| after-icons-hover.png | The pointer over the scissors: name, shortcut, Windows shortcut. |
| before-characters.png / after-characters.png | Characters tab, Swedish layout. After: six small cards across, the hint line above the grid at rest. |
| after-characters-hover-at.png | The pointer on "@": its keys (⌥2) in the hint line. |
| after-characters-hover-deadkey.png | The pointer on "~": a dead key, shown as two steps (⌥¨ then Space). |
| after-characters-favorite.png | "@" starred: the Favorites section, amber star at rest. The star was removed again afterwards. |
| before-cheatsheet-search.png / after-cheatsheet-search.png | Cheat sheet, search "rename". |
| before-empty.png / after-empty.png | An empty state: Clipboard search with no matches. |
| contrast-white-*.png / contrast-black-*.png | The after panel over a solid white and a solid black window, captured as the screen region (`screencapture -R`), used for the contrast readings. |
| part0-glyph-proof.png | Part 0: keycaps and character cards with the bundled fonts, without and with the system font for ⌘ ⌥ ⌃ ⇧ ⌫ ⏎. |

Not shown: the hotkey warning. Another process holding ⌃⌥⌘W through
`RegisterEventHotKey`, also with `kEventHotKeyExclusive`, did not make
WinDummy's registration fail, so the warning did not appear.

Hover in "before": with the same synthetic pointer events, the `ddb6d78`
build showed no row hover. SwiftUI's `onHover` reports the pointer only some of
the time while the app is not active, which a non-activating panel never is.
The after build detects hover with an AppKit tracking area instead
(`Views/PointerHover.swift`).
