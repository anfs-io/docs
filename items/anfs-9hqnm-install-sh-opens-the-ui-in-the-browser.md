---
type: item
id: anfs-9hqnm
title: "install.sh opens the ui in the browser at the end, unless headless or --no-ui"
kind: task
state: draft
unit_id: docs-cleanup
name: goblin
created_at: "2027-01-01T08:35:54+08:00"
epic_id: anfs-az85u
generated: {by: claude, at: "2027-01-01T08:35:55+08:00"}
---

# install.sh opens the ui in the browser at the end, unless headless or --no-ui

## What (the person, 2027-01-01; the epic anfs-az85u; the first run on a new Mac today)

After `install.sh` finishes, the ui opens in the person's browser at its first page, so a new person is onboarded from there (Add a space, Launch agent).

- Default on where there is a desktop: macOS in a GUI session, Linux with DISPLAY or WAYLAND_DISPLAY. Never on a headless install: over SSH (SSH_CONNECTION, SSH_TTY), no display, CI, or with `--no-ui` (and `_ANFS_INSTALL_NO_UI=1`). The URL is always printed, opened or not.
- The ui must be running and answering before the browser opens (a bounded wait on `anfs ui status`); if it is not, the install says so and how to start it, and does not open a dead page.
- The kernel README calls the developer's line out, with what it does (installs, sets up, opens the ui) and the headless variant.
