# taomarchy-one-icon-height

Every icon on the Omarchy bar is drawn at one height, a little taller than the
digits next to it.

Omarchy fits a bar icon by its longer side. A square icon (a speaker, a bell)
then stands taller than a wide one (a cloud, the Wi-Fi fan), and a count or a
percentage written beside an icon is set larger than the clock. With this
tweak:

- every icon has the same height, a sixth taller than the digits of the bar's
  text, on whole screen pixels; a wide icon gets wider, a square one a little
  smaller;
- a count or percentage beside an icon is set in the bar's text size;
- every text of the bar (the clock, workspace numbers, labels) is put on the
  same middle line as the icons; on a screen with a fractional scale Omarchy
  leaves it a screen pixel lower;
- icons stay in their slots.

It works on every icon the bar draws through Omarchy's own bar button, also
those of plugins and tray apps, on every screen, and on icons that appear
later. A plugin that draws its icon by itself keeps its own size.

## Install

```
git clone https://github.com/praxis-dev/taomarchy-one-icon-height ~/.local/share/taomarchy-one-icon-height
~/.local/share/taomarchy-one-icon-height/install.sh
```

The plugin goes on the bar as a widget that shows nothing and takes no room.
Its one setting, in the bar's settings or in `shell.json`, is `height`: the
icon height in pixels, or 0 for the rule above.

It changes no file of Omarchy and survives updates.

## Uninstall

```
~/.local/share/taomarchy-one-icon-height/install.sh --remove
```
