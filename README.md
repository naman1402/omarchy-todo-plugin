# Todos for Omarchy

An early prototype of a local checklist in the Omarchy bar. Click the
checkmark icon to open a centered panel on the focused display. Pick Daily,
Weekly, or Monthly, then use the arrows to move between periods or the button
under the heading to jump back to the current one.

Enter adds a task. Click a checkbox to complete it, click its title to edit
it, and use × on the row to delete it. Escape or a click outside closes the panel.
Each day, Monday–Sunday week, and month has a separate checklist.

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
