# Omarchy Todo Plugin

## Project context

Build a Notion-like todo plugin for the Omarchy desktop shell. The GitHub owner
is `naman1402`; the repository is `omarchy-todo-plugin` and must remain private
until the owner explicitly requests publication.

The long-term intent is to publish the plugin in the Omarchy plugin marketplace.

## First prototype

- A configurable bar icon defaults to 📋 and opens a native overlay centered
  on the focused display. The shell owns the overlay lifecycle and a single
  instance owns task state. The layout uses Omarchy theme colors and square
  checkboxes. Escape or clicking outside closes the overlay.
- The Daily, Weekly, and Monthly tabs split the full header equally.
  Daily opens on today and labels each day by weekday. Weekly shows a
  Monday–Sunday range. Monthly shows the month and year. Each tab has
  previous/next controls and highlights the current period. Daily navigation
  stops at Monday and Sunday of the current week.
- Each period has its own list keyed by its local calendar start date. Add,
  edit, check off, and delete tasks. Enter submits a new task. Erasing a title
  removes the task and focuses the next row or the new-task field. The local
  JSON under XDG state survives closing the overlay or restarting the shell.
- Up and Down from the empty new-task field select tasks without entering their title
  editors. Enter toggles completion and Backspace deletes the selected task.
  The visible selection follows the keyboard after the list saves.
- Ctrl+Left and Ctrl+Right move between periods. Alt+Left and Alt+Right cycle
  tabs. These actions are available from the empty composer and buttons,
  leaving native cursor movement available while editing titles or drafts.
- Long task titles show their beginning and truncate the end until edited.
- Ctrl+Z restores the last deleted task to its original period and position.
  Text fields keep their native undo while an edit can be undone.
- Recurrence, carry-over, and synchronization are later design questions.
- Commit at meaningful milestones and update this file as behavior and
  verification change.

## Current code and checks

- `manifest.json` registers `io.github.naman1402.todo` as a bar widget and an
  overlay. `BarWidget.qml` toggles it through shell IPC. `TodoOverlay.qml`
  owns the layout and actions and updates rows in place so edits preserve
  keyboard focus. `TodoStore.qml` serializes the small local file atomically,
  and `Periods.js` handles local calendar arithmetic.
- `README.md` has local install and manual smoke steps. Run
  `node --test tests/periods.test.cjs` for calendar boundary coverage. The
  GitHub Actions workflow runs the same tests and checks manifest entry files.
- Verify runtime behavior after changing QML. On Omarchy 4.0.2, the overlay
  highlighted the current day, week, and month and stopped at Monday and
  Sunday. The live keyboard check covered adding, selecting, toggling,
  deleting, and moving selection to the next row. On Omarchy 4.5.0 with
  Quickshell 0.3.2, the isolated keyboard check also covered tab and period
  navigation, restoring a deleted row with Ctrl+Z immediately after adding
  tasks, and reloading saved tasks after a shell restart. Standalone Qt
  linting cannot fully resolve Quickshell dynamic types or Omarchy theme
  properties.

## Development guidance

- Use the Omarchy skill when configuring the installed desktop or testing there.
- Inspect the installed shell runtime and a similar built-in plugin before
  choosing APIs. Manifest validation alone does not prove QML compatibility.
- Develop in this repository. Keep installation and test changes user-owned
  under `~/.config/omarchy/plugins/<plugin-id>/`; never edit packaged files under
  `/usr/share/omarchy/`.
- Use a unique namespaced plugin ID outside `omarchy.*`; agree on the permanent
  ID before publication.
- Run inside the existing Omarchy shell process. Use supported shell APIs,
  theme tokens, and accessible keyboard interactions.
- Prefer the smallest complete solution and existing shell components. Avoid
  dependencies, abstractions, and optional features without a concrete need.
- Preserve user tasks and unrelated desktop configuration. Back up configuration
  before installation changes and keep task data separate from plugin code.
- Test task behavior and persistence, validate the manifest, lint QML against
  the installed runtime, and verify actual loading and interactions in the shell.
  State clearly which checks were run and which remain unverified.
- Never commit tokens, passwords, personal task data, or machine-specific backups.

## Eventual marketplace publication

Publication is a later phase, not authorized by the initial repository setup.
Before submission, prepare one plugin per public GitHub repository with a root
`manifest.json`, `README.md` documenting installation, usage, dependencies and
removal, a `LICENSE`, and optionally a preview image. Confirm the license and
ownership of reused code and assets with the owner.

Recheck the current marketplace requirements, compatibility checks, submission
form, and exact-commit verification/update process before publishing:

- https://plugins.omarchy.org/develop.html
- https://plugins.omarchy.org/publish.html
- https://github.com/omacom/omarchy-plugin-marketplace/blob/main/SUBMISSION.md
