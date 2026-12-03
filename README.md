# Todos for Omarchy

An early prototype of a local checklist in the Omarchy bar. Click 📋 to open
a centered panel on the focused display. Pick Daily, Weekly, or Monthly and
use the arrows to move between periods. Daily stays within the current
Monday–Sunday week. The panel opens on today, and each tab highlights its
current period.

Type a task and press Enter to add it. Click a checkbox to complete it and
click its title to edit it. Erase the title to delete the task. Focus moves to
the next row, or to the new-task field if that was the last row.
Escape or a click outside closes the panel.
Each day, Monday–Sunday week, and month has a separate checklist.

From the empty new-task field, Up selects the last task and Down selects the first.
Use Up and Down to move the highlight, Enter to toggle completion, and
Backspace to delete the selected task. Moving past the end of the list
returns to the new-task field. Click a title to edit its text.
Ctrl+Z restores the last deleted task to its original period. While editing
text, Ctrl+Z first undoes the text edit.

Set the bar icon to an emoji or glyph with:

```bash
omarchy bar set io.github.naman1402.todo icon '📋'
```

## Try locally

From the repository root on an Omarchy desktop with `omarchy-shell` running:

```bash
plugin_dir="$HOME/.config/omarchy/plugins/io.github.naman1402.todo"
omarchy plugin validate "$PWD"
install -d "$plugin_dir"
install -m 644 manifest.json BarWidget.qml TodoOverlay.qml TodoStore.qml Periods.js "$plugin_dir/"
omarchy-shell shell rescanPlugins
omarchy plugin enable io.github.naman1402.todo --section right
```

Use the bar icon or run `omarchy-shell shell toggle io.github.naman1402.todo`.
After an edit, copy the files again and rescan. If the shell holds on to an
old QML component after a loader error, run `omarchy restart shell`.

Try adding a task today and another tomorrow, check one off, then close and
reopen the panel to confirm both lists are saved. Repeat for a week and a month.
The date tests run with `node --test tests/periods.test.cjs`.

The runtime uses Omarchy's Quickshell, Hyprland, and `mkdir` from coreutils.
Only the date tests need Node.js. This prototype was exercised on Omarchy 4.0.2.

Run `omarchy plugin disable io.github.naman1402.todo` to hide it, or
`omarchy plugin remove io.github.naman1402.todo` to remove the installed copy.
Tasks live in `${XDG_STATE_HOME:-~/.local/state}/omarchy-todo-plugin/tasks.json`
and stay on disk when the plugin is removed.
