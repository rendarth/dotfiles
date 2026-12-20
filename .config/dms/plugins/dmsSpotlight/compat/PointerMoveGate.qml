import QtQuick

QtObject {
    id: gate

    property Item referenceItem: null
    property bool _hasLast: false
    property real _lastX: 0
    property real _lastY: 0

    function reset() {
        gate._hasLast = false
    }

    function moved(item, mouse) {
        if (!item || !mouse) return false
        var pt = gate.referenceItem
            ? item.mapToItem(gate.referenceItem, mouse.x, mouse.y)
            : Qt.point(mouse.x, mouse.y)
        if (!gate._hasLast) {
            gate._hasLast = true
            gate._lastX = pt.x
            gate._lastY = pt.y
            return false
        }
        var dx = Math.abs(pt.x - gate._lastX)
        var dy = Math.abs(pt.y - gate._lastY)
        gate._lastX = pt.x
        gate._lastY = pt.y
        return dx >= 1 || dy >= 1
    }
}
