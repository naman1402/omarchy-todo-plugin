import QtQuick
import Quickshell
import qs.Ui as Ui

Ui.BarWidget {
    id: root
    moduleName: "io.github.naman1402.todo"
    implicitWidth: button.implicitWidth
    implicitHeight: button.implicitHeight

    Ui.BarIconButton {
        id: button
        anchors.fill: parent
        bar: root.bar
        text: String(root.setting("icon", "📋")).trim() || "📋"
        tooltipText: "Todos"
        onPressed: function(buttonCode) {
            if (buttonCode === Qt.LeftButton)
                Quickshell.execDetached(["omarchy-shell", "shell", "toggle", root.moduleName])
        }
    }
}
