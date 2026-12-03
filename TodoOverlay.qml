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
    property var adding: null
    property var deletion: null
    property var lastDeleted: null
    property bool restoring: false
    property int selectedTask: -1
    property date today: new Date()
    property date date: today
    readonly property var tabLabels: ["Daily", "Weekly", "Monthly"]
    readonly property string period: Periods.key(date, tab)
    readonly property bool currentPeriod: period === Periods.key(today, tab)
    readonly property var tasks: store.lists[period] || []
    readonly property color ink: Commons.Color.menu.text
    readonly property color quiet: Qt.alpha(ink, 0.65)
    readonly property int unit: Commons.Style.space(8)
    onSelectedTaskChanged: syncSelection()
    onTasksChanged: syncRows()
    onPeriodChanged: {
        selectedTask = -1
        list.positionViewAtBeginning()
    }

    function open() {
        today = new Date()
        date = today
        tab = 0
        selectedTask = -1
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

    function selectTab(nextTab) {
        if (tab === nextTab) return
        tab = nextTab
        date = today
    }

    function canMovePeriod(step) {
        return tab !== 0 || Periods.canMoveDaily(date, today, step)
    }

    function movePeriod(step) {
        if (canMovePeriod(step)) date = Periods.move(date, tab, step)
    }

    function handleNavigation(event) {
        if (event.key !== Qt.Key_Left && event.key !== Qt.Key_Right) return
        const step = event.key === Qt.Key_Left ? -1 : 1
        if (event.modifiers === Qt.ControlModifier) {
            movePeriod(step)
        } else if (event.modifiers === Qt.AltModifier) {
            if (!event.isAutoRepeat)
                selectTab((tab + step + tabLabels.length) % tabLabels.length)
        } else {
            return
        }
        event.accepted = true
    }

    function addTask() {
        const title = composer.text.trim()
        if (!title || !store.writable) return
        adding = composer.text
        store.save(period, tasks.concat({ title: title, done: false }))
    }

    function updateTask(index, title, done) {
        if (!title || !store.writable) return
        const next = tasks.slice()
        next[index] = { title: title, done: done }
        store.save(period, next)
    }

    function deleteTask(index, viaKeyboard) {
        if (!store.writable) return
        const next = tasks.slice()
        const task = next.splice(index, 1)[0]
        if (!task) return
        deletion = { index: index, period: period, task: task, viaKeyboard: viaKeyboard }
        store.save(period, next)
    }

    function handleUndo(event, editingText) {
        if (editingText || !lastDeleted || !event.matches(StandardKey.Undo)) return
        event.accepted = true
        if (event.isAutoRepeat || !store.writable) return
        const deleted = lastDeleted
        const next = (store.lists[deleted.period] || []).slice()
        next.splice(deleted.index, 0, deleted.task)
        restoring = true
        store.save(deleted.period, next)
    }

    function selectTask(index) {
        selectedTask = index >= 0 && index < tasks.length ? index : -1
    }

    function syncSelection() {
        if (!list) return
        list.currentIndex = selectedTask
        if (selectedTask >= 0) list.positionViewAtIndex(selectedTask, ListView.Contain)
    }

    function syncRows() {
        if (!rows) return
        // Keep the pressed or focused control alive when a title saves.
        for (let i = 0; i < tasks.length; i++) {
            const task = tasks[i]
            if (i >= rows.count) {
                rows.append({ taskTitle: task.title, taskDone: task.done })
                continue
            }
            const row = rows.get(i)
            if (row.taskTitle !== task.title) rows.setProperty(i, "taskTitle", task.title)
            if (row.taskDone !== task.done) rows.setProperty(i, "taskDone", task.done)
        }
        if (rows.count > tasks.length) rows.remove(tasks.length, rows.count - tasks.length)
        Qt.callLater(root.syncSelection)
    }

    function moveSelection(step) {
        if (selectedTask < 0) selectTask(step < 0 ? tasks.length - 1 : 0)
        else selectTask(selectedTask + step)
    }

    function focusAfterDelete(deleted) {
        if (!opened || period !== deleted.period) return
        const index = deleted.index
        if (deleted.viaKeyboard) {
            if (composer.activeFocus) selectTask(index)
            return
        }
        if (index >= tasks.length) {
            composer.forceActiveFocus()
            return
        }
        list.forceLayout()
        list.positionViewAtIndex(index, ListView.Contain)
        list.forceLayout()
        const row = list.itemAtIndex(index)
        if (row) row.focusTitle()
        else composer.forceActiveFocus()
    }

    ListModel {
        id: rows
        Component.onCompleted: root.syncRows()
    }

    TodoStore {
        id: store
        onListsChanged: {
            // A submitted draft must leave no text undo history.
            if (root.adding !== null && composer.text === root.adding) composer.text = ""
            root.adding = null
            if (root.restoring) {
                const restored = root.lastDeleted
                root.lastDeleted = null
                if (restored.period === root.period && composer.activeFocus && !composer.text)
                    root.selectTask(restored.index)
            }
            if (root.deletion) {
                const deleted = root.deletion
                root.lastDeleted = deleted
                Qt.callLater(() => root.focusAfterDelete(deleted))
            }
        }
        onPendingChanged: {
            if (store.pending !== null) return
            root.adding = null
            root.deletion = null
            root.restoring = false
        }
    }
    component Action: Controls.Button {
        id: action
        palette.buttonText: root.ink
        font.family: Commons.Style.font.family
        font.pixelSize: Commons.Style.font.body
        padding: root.unit
        opacity: enabled ? 1 : 0.35
        Keys.onPressed: event => root.handleNavigation(event)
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
                Keys.onPressed: event => root.handleUndo(event, false)

                RowLayout {
                    Layout.fillWidth: true
                    uniformCellSizes: true
                    Controls.ButtonGroup { id: tabs }
                    Repeater {
                        model: root.tabLabels
                        Action {
                            required property int index
                            required property string modelData
                            Layout.fillWidth: true
                            text: modelData
                            checkable: true
                            checked: root.tab === index
                            Controls.ButtonGroup.group: tabs
                            onClicked: root.selectTab(index)
                        }
                    }
                }

                Rectangle { Layout.fillWidth: true; implicitHeight: 1; color: Qt.alpha(root.ink, 0.15) }

                RowLayout {
                    Layout.fillWidth: true
                    Action {
                        text: "‹"
                        Accessible.name: "Previous period"
                        enabled: root.canMovePeriod(-1)
                        onClicked: root.movePeriod(-1)
                    }
                    Item {
                        Layout.fillWidth: true
                        implicitHeight: heading.implicitHeight + root.unit
                        Rectangle {
                            anchors.centerIn: parent
                            width: Math.min(parent.width, heading.implicitWidth + root.unit * 2)
                            height: parent.height
                            radius: root.unit / 2
                            color: Qt.alpha(Commons.Color.accent, 0.14)
                            border.color: Qt.alpha(Commons.Color.accent, 0.5)
                            visible: root.currentPeriod
                        }
                        Text {
                            id: heading
                            anchors.centerIn: parent
                            width: Math.min(implicitWidth, parent.width)
                            text: root.periodTitle()
                            Accessible.name: root.currentPeriod ? text + ", current period" : text
                            color: root.currentPeriod ? Commons.Color.accent : root.ink
                            font.family: Commons.Style.font.family
                            font.pixelSize: Commons.Style.font.title
                            font.bold: true
                            elide: Text.ElideRight
                        }
                    }
                    Action {
                        text: "›"
                        Accessible.name: "Next period"
                        enabled: root.canMovePeriod(1)
                        onClicked: root.movePeriod(1)
                    }
                }

                ListView {
                    id: list
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true
                    model: rows
                    currentIndex: -1
                    highlightMoveDuration: 0
                    highlightResizeDuration: 0
                    highlight: Rectangle {
                        radius: root.unit / 2
                        color: Qt.alpha(Commons.Color.accent, 0.14)
                        border.color: Qt.alpha(Commons.Color.accent, 0.5)
                        visible: composer.activeFocus && root.selectedTask >= 0
                    }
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
                        required property string taskTitle
                        required property bool taskDone
                        readonly property color titleColor: taskDone ? root.quiet : root.ink
                        width: list.width - root.unit
                        spacing: root.unit
                        function focusTitle() { titleField.forceActiveFocus() }

                        Controls.CheckBox {
                            id: checkbox
                            checked: row.taskDone
                            enabled: store.loaded
                            Accessible.name: row.taskTitle
                            Keys.onPressed: event => root.handleNavigation(event)
                            nextCheckState: function() { return checkState }
                            onClicked: root.updateTask(row.index, row.taskTitle, !row.taskDone)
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
                            id: titleField
                            Layout.fillWidth: true
                            Layout.minimumWidth: 0
                            text: row.taskTitle
                            color: activeFocus ? row.titleColor : "transparent"
                            font.family: Commons.Style.font.family
                            font.pixelSize: Commons.Style.font.body
                            font.strikeout: row.taskDone
                            readOnly: !store.loaded
                            autoScroll: activeFocus
                            clip: true
                            Accessible.name: "Edit task"
                            selectByMouse: true
                            background: Rectangle {
                                radius: root.unit / 2
                                color: titleField.activeFocus ? Commons.Color.menu.selectedBackground : "transparent"
                            }
                            Text {
                                anchors.fill: parent
                                anchors.leftMargin: titleField.leftPadding
                                anchors.rightMargin: titleField.rightPadding
                                verticalAlignment: Text.AlignVCenter
                                visible: !titleField.activeFocus
                                text: row.taskTitle
                                textFormat: Text.PlainText
                                elide: Text.ElideRight
                                font: titleField.font
                                color: row.titleColor
                            }
                            Keys.onPressed: function(event) {
                                root.handleUndo(event, canUndo)
                                // A held key can outlive the row it just deleted.
                                if (event.key === Qt.Key_Backspace && event.isAutoRepeat
                                    && text === row.taskTitle)
                                    event.accepted = true
                            }
                            onTextEdited: if (!text.trim()) root.deleteTask(row.index, false)
                            onEditingFinished: {
                                const title = text.trim()
                                if (title && title !== row.taskTitle)
                                    root.updateTask(row.index, title, row.taskDone)
                                text = Qt.binding(() => row.taskTitle)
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

                Controls.TextField {
                    id: composer
                    Layout.fillWidth: true
                    placeholderText: "Add a task…"
                    Accessible.name: root.tasks[root.selectedTask]
                        ? "Selected task: " + root.tasks[root.selectedTask].title : "New task"
                    readOnly: !store.loaded
                    color: root.ink
                    placeholderTextColor: root.quiet
                    font.family: Commons.Style.font.family
                    font.pixelSize: Commons.Style.font.body
                    selectByMouse: true
                    onActiveFocusChanged: if (!activeFocus) root.selectedTask = -1
                    onTextEdited: root.selectedTask = -1
                    onAccepted: root.addTask()
                    Keys.onPressed: function(event) {
                        root.handleUndo(event, canUndo)
                        if (event.accepted) return
                        if (text.length) return
                        root.handleNavigation(event)
                        if (event.accepted) return
                        if (event.key === Qt.Key_Up || event.key === Qt.Key_Down) {
                            root.moveSelection(event.key === Qt.Key_Up ? -1 : 1)
                            event.accepted = true
                            return
                        }
                        const task = root.tasks[root.selectedTask]
                        if (!task) return
                        if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                            if (!event.isAutoRepeat) root.updateTask(root.selectedTask, task.title, !task.done)
                            event.accepted = true
                        } else if (event.key === Qt.Key_Backspace) {
                            if (!event.isAutoRepeat) root.deleteTask(root.selectedTask, true)
                            event.accepted = true
                        }
                    }
                    background: Rectangle {
                        radius: root.unit / 2
                        color: Commons.Color.menu.selectedBackground
                        border.color: composer.activeFocus ? Commons.Color.accent : "transparent"
                    }
                }
            }
        }
    }
}
