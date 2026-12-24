---
type: note
title: "Notifications, for developers"
description: "Notifications are core's: anfs notify delivers, anfsd's notify: person rules choose, the hub tells of every host's; how to change and test them."
unit: chorus
items: [anfs-hgiui, anfs-9i7j]
---

# Notifications, for developers

Since 2026-12-20 (anfs-hgiui decisions 4, 8 and 12; anfs-9i7j). For consumers, core/docs's
signals-events-work ("Notifications") and core/anfsd's README.

## Where each part lives

| Part | Where | Why there |
| --- | --- | --- |
| Delivery | core/anfs: `anfs notify [--group G] [--from W] [-n] [--json] -- <title> <message>` (`lib/anfs/notify.sh`) | One notifier for every caller (anfsd, `chorus report --notify`, a script), daemon or not; its settings are `ANFS_NOTIFY*` in anfs.env |
| Which events | anfsd: a space's `rules:` entry `- {on: <type>, notify: person}` (`internal/space/notify.go`) | anfsd already has the bus consumer, the batching and `rules:` (decision 12) |
| The bus reader | anfsd: `internal/notify` (the sink) | Batches 10 s per space, at most one a minute; drops an approval answered within the window |
| The probe | core/anfsd: `anfs bus notify-test` | A host-scope `notify.test` event through the running daemon to `anfs notify` |

Delivery order: `ANFS_NOTIFY_CMD` (run by sh, the text in `ANFS_NOTIFY_TITLE` and
`ANFS_NOTIFY_MESSAGE`, never on its command line), else terminal-notifier, osascript (macOS) or
notify-send with a session bus (Linux). `ANFS_NOTIFY=off` drops, exit 0. No notifier is exit 69.
Each send and each drop is a line in `anfs log anfs` with its reason. anfsd execs `anfs notify`
with a fixed argv, no shell.

## Rules

- Off by default: core enables no event type. Only `notify: person` rules turn anything on; the
  consumer takes `approval.>` only while a rule names `approval.requested`.
- One host tells: the hub (or a host alone) runs the sink for every host's events, and the text
  names a foreign host ("on sapphire"). A leaf runs none; its `notify.json` says "a leaf: the hub
  X notifies". That is anfs-9i7j's no-doubling.
- Core names no stack tool: chorus calls `anfs notify`; the old `CHORUS_NOTIFY*` names are read
  only by stack/chorus's install.sh (once, on upgrade), which also deletes the old chorus-notify
  service.
- Old names: anfsd warns on `ANFSD_NOTIFY=off` (still off), `ANFSD_NOTIFY_CMD` and a top-level
  `notify:` in space.yml (not read).

## Testing

- core: `packages/anfs/tests/notify.bats` (delivery; `ANFS_NOTIFY_OS` stubs the platform),
  `packages/anfsd/tests/bus.bats` (notify-test, the status row).
- runtime: `go test ./internal/notify ./internal/space`; `test/e2e.bats` with `ANFS_CORE_LIB`
  set to a core checkout's `packages/anfs/home/.local/lib/anfs` runs the real `anfs` through a
  running daemon (notify-test, and a `report.filed` rule).
- stack: chorus's `tests/report.bats` (`--notify`), `tests/hooks.bats` (the upgrade removal).
