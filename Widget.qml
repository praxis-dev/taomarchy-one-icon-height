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
// the bar, so its digits are as tall as the clock's.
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

  function walk(item, icon, label, depth) {
    if (!item || depth > 40) return
    if (isIcon(item)) {
      icon(item)
      return
    }
    if (label && hasLabel(item)) label(item)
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

  Component.onDestruction: walk(barRoot(), function(item) { item.scale = 1 },
    function(button) { button.fontSize = Qt.binding(function() { return Style.bar.iconFont }) }, 0)
}
