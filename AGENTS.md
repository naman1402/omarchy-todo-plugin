# Omarchy Todo Plugin

## Project context

Build a Notion-like todo plugin for the Omarchy desktop shell. The GitHub owner
is `naman1402`; the repository is `omarchy-todo-plugin` and must remain private
until the owner explicitly requests publication.

The long-term intent is to publish the plugin in the Omarchy plugin marketplace.
This initial commit establishes the local and GitHub repository only. Discuss
the workflow and agree on behavior before implementing the plugin.

## Workflow to discuss

- A small panel accessible from the top bar for adding, editing, deleting, and
  checking off tasks.
- Organizing tasks across multiple days, with daily, weekly, and monthly options.
- A simple Notion-like experience; this does not imply Notion API integration.
- Decide storage, history, recurrence, navigation, and keyboard behavior with the
  owner. These are open design questions, not settled implementation choices.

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
