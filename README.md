# Todos for Omarchy

Todos adds a local checklist to the Omarchy bar. Click **📋** to open it in
the center of the focused display. Daily opens on today and stays within
the current Monday–Sunday week. Weekly and Monthly can browse earlier or
later periods. Each period has its own list, and the current period is highlighted.

![Daily view showing today's heading, a completed task, and the keyboard selection](assets/daily.png)

| Weekly | Monthly |
| --- | --- |
| ![Weekly checklist with the current Monday–Sunday range](assets/weekly.png) | ![Monthly checklist with the current month and year](assets/monthly.png) |

## Use the checklist

Type a task and press **Enter** to add it. Click a checkbox to toggle completion
or click a title to edit it. Erase a title to delete that task. Longer titles
show their beginning in the list and can be edited in full.

| Shortcut | Action |
| --- | --- |
| **Ctrl + ← / →** | Move to the previous or next day, week, or month in the active tab. |
| **Alt + ← / →** | Cycle between Daily, Weekly, and Monthly. Each tab opens on its current period. |
| **↑ / ↓** | From the empty task field, select the last or first task. Continue with the arrows to move between tasks or return to the field. |
| **Enter** | Add the typed task or toggle the selected task. |
| **Backspace** | Delete the selected task and move to the next task if there is one. |
| **Ctrl + Z** | Restore the most recently deleted task to its original period and position. Text editing uses native undo first. |
| **Esc** | Close the panel. Clicking outside also closes it. |

Use Ctrl or Alt with the arrow keys from the empty task field or a focused
button. When editing a title or draft, the field keeps its normal text shortcuts.

## Install locally

Clone the repository and run this from its root on an Omarchy desktop with
`omarchy-shell` running.

```bash
plugin_dir="$HOME/.config/omarchy/plugins/io.github.naman1402.todo"
omarchy plugin validate "$PWD" &&
  install -d "$plugin_dir" &&
  install -m 644 manifest.json BarWidget.qml TodoOverlay.qml TodoStore.qml Periods.js "$plugin_dir/" &&
  omarchy-shell shell rescanPlugins &&
omarchy plugin enable io.github.naman1402.todo --section right
```

The plugin uses Omarchy's Quickshell shell, Hyprland, and `mkdir` from
coreutils. It has been tested on Omarchy 4.0.2 and 4.5.0.

## Customize the launcher

Set the bar icon to an emoji or glyph.

```bash
omarchy bar set io.github.naman1402.todo icon '📋'
```

To open the panel with the keyboard, add an available shortcut to
`~/.config/hypr/bindings.lua`. This example uses **Super + Alt + T**.

```lua
o.bind("SUPER + ALT + T", "Toggle Todos", "omarchy-shell shell toggle io.github.naman1402.todo")
```

Run `hyprctl reload` and `hyprctl configerrors` to check the binding.
The command toggles the same panel as the bar icon and can also be run directly
from a terminal. On Omarchy 4.5, use a workspace without a fullscreen window
so the panel can receive keyboard input.

## Data and removal

Tasks are stored in `${XDG_STATE_HOME:-$HOME/.local/state}/omarchy-todo-plugin/tasks.json`.
Run `omarchy plugin disable io.github.naman1402.todo` to hide the widget or
`omarchy plugin remove io.github.naman1402.todo` to remove the installed copy.
The task file remains on disk.

## Development

Run `node --test tests/periods.test.cjs` for the local-calendar tests. To test
UI edits, copy the plugin files again and rescan. If the shell keeps using an
old QML component after a loader error, run `omarchy restart shell`. Try adding
tasks on two days, toggling a checkbox, deleting and undoing a task, and
reopening the overlay to check that the lists persist.

## License

[MIT](LICENSE)
