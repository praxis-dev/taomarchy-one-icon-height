# One icon height (Omarchy plugin `praxis-dev.one-icon-height`)

Public, open source, part of taomarchy (interface tweaks for Omarchy). Keep
every detail of a real setup out of code, tests, commits and the README: no
user or host names, no paths of a real home folder, no device or monitor
models, no accounts, no lists of what one person has installed.

- `Widget.qml`: an invisible bar widget. Every two seconds it walks the items
  of the bar window it sits in and binds the `scale` of each `OpticalGlyph`
  (with `paintedSize` set) and `BarIconContent` to `iconHeight /
  paintedHeight`, and the `fontSize` of each `BarIconButton` with a
  `labelText` to the bar's text size.
- It recognises those items by their properties (`paintedHeight`,
  `paintedScale`, `paintedSize`, `contentScale`, `labelText`,
  `glyphPaintedHeight`): recheck them after an Omarchy update.

## Rules

- Never edit `/usr/share/omarchy`.
- No property or function named like one every item has (`top`, `state`).
- Moving a text of the bar to the middle line by its anchors was tried and
  blurs it on a screen with a fractional scale: leave texts where the shell
  puts them.

## Checks

`omarchy plugin validate .`, then in a test desktop with the bar on a screen
at scale 1 and one at 1.5: `measure` of `taomarchy-even-bar-icons` prints one
height for every icon. A running shell keeps a loaded QML file by its path:
after a change, restart the shell or load the plugin under another folder name.
