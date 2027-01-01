---
type: item
id: anfs-9hqnm
title: "install.sh opens the ui in the browser at the end, unless headless or --no-ui"
kind: task
state: done
unit_id: docs-cleanup
name: goblin
created_at: "2027-01-01T08:35:54+08:00"
epic_id: anfs-az85u
closed_at: "2027-01-01T10:25:39+08:00"
generated: {by: claude, at: "2027-01-01T08:35:55+08:00"}
---

# install.sh opens the ui in the browser at the end, unless headless or --no-ui

## What (the person, 2027-01-01; the epic anfs-az85u; the first run on a new Mac today)

After `install.sh` finishes, the ui opens in the person's browser at its first page, so a new person is onboarded from there (Add a space, Launch agent).

- Default on where there is a desktop: macOS in a GUI session, Linux with DISPLAY or WAYLAND_DISPLAY. Never on a headless install: over SSH (SSH_CONNECTION, SSH_TTY), no display, CI, or with `--no-ui` (and `_ANFS_INSTALL_NO_UI=1`). The URL is always printed, opened or not.
- The ui must be running and answering before the browser opens (a bounded wait on `anfs ui status`); if it is not, the install says so and how to start it, and does not open a dead page.
- The kernel README calls the developer's line out, with what it does (installs, sets up, opens the ui) and the headless variant.

## Log

### 2027-01-01

- state: draft → done (claude)
- goblin (kernel 1346c4e4, job goblin-open): install.sh's last step ui_open: URL from anfs ui status --json, said always; on a desktop (macOS launchctl managername Aqua; Linux DISPLAY/WAYLAND_DISPLAY), not SSH/CI/--no-ui/_ANFS_INSTALL_NO_UI=1, waits up to 60 s (_ANFS_INSTALL_UI_WAIT) for anfs ui status, then open/xdg-open; never answering: says so and 'anfs ui up'. Found: the agents door's setup never installed anfs/ui, so a new host had no ui: agents.yml now ends with anfs/ui, and setup restarts the ui after the toolkit (its menu read at start). README: a Developers section with the --dev line and --no-ui. Tests: install-ui.bats (new), setup.bats; setup-repo-layer.bats kept off Homebrew's Ruby.
