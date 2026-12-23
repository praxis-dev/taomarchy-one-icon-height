import QtQuick
import qs.Commons
import qs.Ui

// Shows nothing. It looks through the bar it sits on and scales every icon to
// one height.
//
// Omarchy fits an icon by its longer side, so a wide icon (a cloud, the Wi-Fi
// fan) comes out lower than a square one. Each icon is drawn by one of two
// items of the shell, OpticalGlyph (a glyph of the icon font) or
// BarIconContent (a picture or a drawing). Both say how tall their ink is
// (`paintedHeight`) and keep it centered in themselves, so scaling the item
// about its center changes the height and leaves the icon where it was.
//
// A label beside an icon (a count, a percentage) is set in the text size of
// the bar, so its digits are as tall as the clock's, and every text of the
// bar is put on the same middle line as the icons.
BarWidget {
  id: root

  visible: false
  implicitWidth: 0
  implicitHeight: 0

  readonly property real chosen: Number(root.setting("height", 0)) || 0
  readonly property real pixelRatio: Screen.devicePixelRatio > 0 ? Screen.devicePixelRatio : 1
  // The digits of a label are the measure: an icon a sixth taller reads as
  // one line with them. Whole screen pixels, so the edges stay sharp.
  readonly property real digitHeight: digits.tightBoundingRect.height / 100
  readonly property real iconHeight: chosen > 0
    ? chosen
    : Math.max(1, Math.round(digitHeight * 7 / 6 * pixelRatio)) / pixelRatio

  TextMetrics {
    id: digits
    font.family: root.bar ? root.bar.fontFamily : Style.font.family
    font.pixelSize: Style.font.body * 100
    text: "0"
  }

  function isIcon(item) {
    if (typeof item.paintedHeight !== "number") return false
    if (typeof item.contentScale === "number") return true
    return typeof item.paintedScale === "number" && item.paintedSize > 0
  }

  function fit(item) {
    item.scale = Qt.binding(function() {
      return item.paintedHeight > 0 ? root.iconHeight / item.paintedHeight : 1
    })
  }

  // A button that carries a label beside its icon (a count, a percentage).
  function hasLabel(item) {
    return typeof item.labelText === "string" && item.labelText !== ""
      && typeof item.fontSize === "number" && typeof item.glyphPaintedHeight === "number"
  }

  TextMetrics { id: probe }

  // The texts this widget moved, each with the offset it had before.
  property var moved: []

  // A text of the bar (the clock, a workspace number) is centered by the
  // shell from whole-pixel font metrics, which on a screen with a fractional
  // scale leaves its digits a screen pixel below the middle. Measure the
  // digits a hundred times larger and put their middle on the button's.
  function centerText(button) {
    if (button.centerFigures !== true || button.vertical === true) return
    var children = button.children
    for (var i = 0; i < children.length; i++) {
      var text = children[i]
      if (!text.visible || typeof text.baselineOffset !== "number" || typeof text.text !== "string") continue
      if (text.text === "" || text.text.indexOf("\n") !== -1) continue
      probe.font.family = text.font.family
      probe.font.pixelSize = text.font.pixelSize * 100
      probe.text = "0"
      var ink = probe.tightBoundingRect
      var middle = text.y + text.baselineOffset + (ink.y + ink.height / 2) / 100
      var off = button.height / 2 - middle
      if (Math.abs(off) < 0.02) continue
      var known = false
      for (var k = 0; k < moved.length; k++) if (moved[k].text === text) known = true
      if (!known) moved.push({ text: text, offset: text.anchors.verticalCenterOffset })
      text.anchors.verticalCenterOffset += off
    }
  }

  // The label of a button that places it by its own rule gets the same
  // middle. Omarchy's own button already has it there and is left alone.
  function centerLabel(button) {
    var groups = button.children
    for (var g = 0; g < groups.length; g++) {
      if (groups[g].scale !== 1) continue
      var children = groups[g].children
      for (var i = 0; i < children.length; i++) {
        var text = children[i]
        if (!text.visible || typeof text.baselineOffset !== "number" || text.text !== button.labelText) continue
        probe.font.family = text.font.family
        probe.font.pixelSize = text.font.pixelSize * 100
        probe.text = "0"
        var ink = probe.tightBoundingRect
        var middle = text.mapToItem(button, 0, 0).y + text.baselineOffset + (ink.y + ink.height / 2) / 100
        var off = button.height / 2 - middle
        if (Math.abs(off) >= 0.02) text.y += off
      }
    }
  }

  function walk(item, icon, label, depth) {
    if (!item || depth > 40) return
    if (isIcon(item)) {
      icon(item)
      return
    }
    if (label && hasLabel(item)) label(item)
    else if (label && typeof item.centerFigures === "boolean") centerText(item)
    var children = item.children
    for (var i = 0; i < children.length; i++) walk(children[i], icon, label, depth + 1)
  }

  function barRoot() {
    var item = root
    while (item.parent) item = item.parent
    return item
  }

  function apply() {
    walk(barRoot(), function(item) {
      var wanted = item.paintedHeight > 0 ? root.iconHeight / item.paintedHeight : 1
      if (Math.abs(item.scale - wanted) > 0.001) fit(item)
    }, function(button) {
      // Omarchy writes such a label in the icon font size, larger than the
      // text of the bar. The icon is fitted afterwards, so it does not change.
      if (button.fontSize !== Style.font.body)
        button.fontSize = Qt.binding(function() { return Style.font.body })
      centerLabel(button)
    }, 0)
  }

  // Icons come and go while the bar runs (tray apps, indicators, a widget
  // added in the settings), and nothing tells a widget about its neighbours,
  // so the bar is looked through again every two seconds.
  Timer {
    interval: 2000
    running: true
    repeat: true
    triggeredOnStart: true
    onTriggered: root.apply()
  }

  Component.onDestruction: {
    walk(barRoot(), function(item) { item.scale = 1 }, null, 0)
    for (var i = 0; i < moved.length; i++) {
      try { moved[i].text.anchors.verticalCenterOffset = moved[i].offset } catch (e) {}
    }
  }
}
