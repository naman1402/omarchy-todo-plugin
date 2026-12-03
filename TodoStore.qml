import QtQuick
import Quickshell
import Quickshell.Io

Item {
    id: root
    readonly property string directory: (Quickshell.env("XDG_STATE_HOME")
        || Quickshell.env("HOME") + "/.local/state") + "/omarchy-todo-plugin"
    property var lists: ({})
    property var pending: null
    property bool directoryReady: false
    property bool loaded: false
    property string error: ""
    readonly property bool writable: loaded && pending === null

    function save(key, tasks) {
        if (!writable) return
        const next = Object.assign({}, lists)
        if (tasks.length) next[key] = tasks
        else delete next[key]
        pending = next
        error = ""
        file.setText(JSON.stringify({ version: 1, lists: next }, null, 2) + "\n")
    }

    Process {
        command: ["mkdir", "-p", "-m", "700", root.directory]
        running: true
        onExited: function(code) {
            if (code === 0) root.directoryReady = true
            else root.error = "Couldn't create the task storage folder."
        }
    }

    FileView {
        id: file
        path: root.directoryReady ? root.directory + "/tasks.json" : ""
        atomicWrites: true
        // shortcut: serialize the small local file on the UI thread; use an async queue if writes become slow.
        blockWrites: true
        printErrors: false
        onLoaded: {
            try {
                const data = JSON.parse(text())
                if (data.version !== 1 || !data.lists || typeof data.lists !== "object"
                    || Array.isArray(data.lists) || !Object.values(data.lists).every(tasks =>
                        Array.isArray(tasks) && tasks.every(task => task && typeof task.title === "string"
                            && typeof task.done === "boolean")))
                    throw new Error("Invalid task data")
                root.lists = data.lists
                root.loaded = true
            } catch (error) {
                root.error = "Couldn't read saved tasks. The file has been left intact."
            }
        }
        onLoadFailed: function(error) {
            if (!root.directoryReady) return
            if (error === FileViewError.FileNotFound) root.loaded = true
            else root.error = "Couldn't read the task file."
        }
        onSaved: {
            root.lists = root.pending
            root.pending = null
        }
        onSaveFailed: {
            root.pending = null
            root.error = "Couldn't save the change. Try again."
        }
    }
}
