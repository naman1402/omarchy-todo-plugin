pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls as Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.Commons as Commons
import "Periods.js" as Periods

Item {
    id: root
    property var shell: null
    property bool opened: false
    property ShellScreen output: null
    property int tab: 0
    property bool adding: false
    property date today: new Date()
    property date date: today
    readonly property string period: Periods.key(date, tab)
    readonly property var tasks: store.lists[period] || []
    readonly property bool isCurrent: period === Periods.key(today, tab)
    readonly property color ink: Commons.Color.menu.text
    readonly property color quiet: Qt.alpha(ink, 0.65)
    readonly property int unit: Commons.Style.space(8)
    onPeriodChanged: list.positionViewAtBeginning()

    function open() {
        today = new Date()
        date = today
        tab = 0
        const monitor = Hyprland.focusedMonitor
        output = Quickshell.screens.find(screen => monitor && screen.name === monitor.name)
            || Quickshell.screens[0] || null
        opened = true
        Qt.callLater(() => composer.forceActiveFocus())
    }

    function close() {
        opened = false
    }

    function dismiss() {
        close()
        if (shell) shell.hide("io.github.naman1402.todo")
    }

    function periodTitle() {
        const first = Periods.start(date, tab)
        if (tab === 0) return Qt.formatDate(first, "dddd")
        if (tab === 2) return Qt.formatDate(first, "MMMM yyyy")
        const last = Periods.move(first, 0, 6)
        return Qt.formatDate(first, "MMM d") + " – " + Qt.formatDate(last, "MMM d, yyyy")
    }

    function addTask() {
        const title = composer.text.trim()
        if (!title || !store.writable) return
        adding = true
        store.save(period, tasks.concat({ title: title, done: false }))
    }

    function updateTask(index, title, done) {
        if (!title || !store.writable) return
        const next = tasks.slice()
        next[index] = { title: title, done: done }
        store.save(period, next)
    }

    TodoStore {
        id: store
        onListsChanged: {
            if (root.adding) composer.clear()
            root.adding = false
        }
        onPendingChanged: if (store.pending === null) root.adding = false
    }
    component Action: Controls.Button {
        id: action
        palette.buttonText: root.ink
        font.family: Commons.Style.font.family
        font.pixelSize: Commons.Style.font.body
        padding: root.unit
        background: Rectangle {
            radius: root.unit / 2
            color: action.checked || action.hovered || action.activeFocus
                ? Commons.Color.menu.selectedBackground : "transparent"
            border.color: action.activeFocus ? Commons.Color.accent : "transparent"
        }
    }

    PanelWindow {
        id: window
        screen: root.output
        visible: root.opened
        anchors { top: true; bottom: true; left: true; right: true }
        exclusionMode: ExclusionMode.Ignore
        color: "transparent"
        WlrLayershell.namespace: "omarchy-todo"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

        Rectangle {
            anchors.fill: parent
            color: Commons.Color.menu.scrim
            MouseArea { anchors.fill: parent; onClicked: root.dismiss() }
        }

        Rectangle {
            id: card
            anchors.centerIn: parent
            width: Math.min(Commons.Style.space(520), window.width - root.unit * 4)
            height: Math.min(Commons.Style.space(440), window.height - root.unit * 4)
            radius: Commons.Style.cornerRadius
            color: Commons.Color.menu.background
            border.color: Qt.alpha(root.ink, 0.2)
            MouseArea { anchors.fill: parent }

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: root.unit * 3
                spacing: root.unit
                Keys.onEscapePressed: root.dismiss()

                RowLayout {
                    Layout.fillWidth: true
                    Controls.ButtonGroup { id: tabs }
                    Repeater {
                        model: ["Daily", "Weekly", "Monthly"]
                        Action {
                            required property int index
                            required property string modelData
                            text: modelData
                            checkable: true
                            checked: root.tab === index
                            Controls.ButtonGroup.group: tabs
                            onClicked: {
                                if (root.tab === index) return
                                root.tab = index
                                root.date = root.today
                            }
                        }
                    }
                    Item { Layout.fillWidth: true }
                    Action { text: "×"; Accessible.name: "Close todos"; onClicked: root.dismiss() }
                }

                Rectangle { Layout.fillWidth: true; implicitHeight: 1; color: Qt.alpha(root.ink, 0.15) }

                RowLayout {
                    Layout.fillWidth: true
                    Action {
                        text: "‹"
                        Accessible.name: "Previous period"
                        onClicked: root.date = Periods.move(root.date, root.tab, -1)
                    }
                    Text {
                        Layout.fillWidth: true
                        text: root.periodTitle()
                        color: root.ink
                        font.family: Commons.Style.font.family
                        font.pixelSize: Commons.Style.font.title
                        font.bold: true
                        elide: Text.ElideRight
                        horizontalAlignment: Text.AlignHCenter
                    }
                    Action {
                        text: "›"
                        Accessible.name: "Next period"
                        onClicked: root.date = Periods.move(root.date, root.tab, 1)
                    }
                }

                Action {
                    Layout.alignment: Qt.AlignHCenter
                    text: ["Today", "This week", "This month"][root.tab]
                    enabled: !root.isCurrent
                    onClicked: {
                        root.today = new Date()
                        root.date = root.today
                    }
                }

                ListView {
                    id: list
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true
                    model: root.tasks
                    Controls.ScrollBar.vertical: Controls.ScrollBar {}

                    Text {
                        anchors.centerIn: parent
                        visible: list.count === 0 && store.loaded
                        text: "No tasks yet"
                        color: root.quiet
                        font.pixelSize: Commons.Style.font.body
                        font.family: Commons.Style.font.family
                    }

                    delegate: RowLayout {
                        id: row
                        required property int index
                        required property var modelData
                        width: list.width - root.unit
                        spacing: root.unit

                        Controls.CheckBox {
                            id: checkbox
                            checked: row.modelData.done
                            enabled: store.writable
                            Accessible.name: row.modelData.title
                            nextCheckState: function() { return checkState }
                            onClicked: root.updateTask(row.index, row.modelData.title, !row.modelData.done)
                            indicator: Rectangle {
                                x: checkbox.leftPadding
                                y: (checkbox.height - height) / 2
                                width: root.unit * 2
                                height: width
                                radius: 3
                                color: checkbox.checked ? Commons.Color.accent : "transparent"
                                border.color: checkbox.activeFocus ? Commons.Color.accent : root.quiet
                                Text {
                                    anchors.centerIn: parent
                                    text: "✓"
                                    visible: checkbox.checked
                                    color: Commons.Color.menu.background
                                    font.bold: true
                                    font.pixelSize: parent.width * 0.8
                                }
                            }
                        }

                        Controls.TextField {
                            Layout.fillWidth: true
                            text: row.modelData.title
                            color: row.modelData.done ? root.quiet : root.ink
                            font.family: Commons.Style.font.family
                            font.pixelSize: Commons.Style.font.body
                            font.strikeout: row.modelData.done
                            readOnly: !store.writable
                            Accessible.name: "Edit task"
                            selectByMouse: true
                            background: Rectangle {
                                radius: root.unit / 2
                                color: parent.activeFocus ? Commons.Color.menu.selectedBackground : "transparent"
                            }
                            onEditingFinished: {
                                const title = text.trim()
                                if (title && title !== row.modelData.title)
                                    root.updateTask(row.index, title, row.modelData.done)
                                text = Qt.binding(() => row.modelData.title)
                            }
                        }

                        Action {
                            text: "×"
                            Accessible.name: "Delete " + row.modelData.title
                            enabled: store.writable
                            onClicked: {
                                const next = root.tasks.slice()
                                next.splice(row.index, 1)
                                store.save(root.period, next)
                            }
                        }
                    }
                }

                Text {
                    Layout.fillWidth: true
                    visible: store.error !== ""
                    text: store.error
                    color: Commons.Color.urgent
                    wrapMode: Text.Wrap
                }

                RowLayout {
                    Layout.fillWidth: true
                    Controls.TextField {
                        id: composer
                        Layout.fillWidth: true
                        placeholderText: "Add a task…"
                        Accessible.name: "New task"
                        readOnly: !store.writable
                        color: root.ink
                        placeholderTextColor: root.quiet
                        font.family: Commons.Style.font.family
                        font.pixelSize: Commons.Style.font.body
                        selectByMouse: true
                        onAccepted: root.addTask()
                        background: Rectangle {
                            radius: root.unit / 2
                            color: Commons.Color.menu.selectedBackground
                            border.color: composer.activeFocus ? Commons.Color.accent : "transparent"
                        }
                    }
                    Action {
                        text: "Add"
                        enabled: store.writable && composer.text.trim().length > 0
                        onClicked: root.addTask()
                    }
                }
            }
        }
    }
}
