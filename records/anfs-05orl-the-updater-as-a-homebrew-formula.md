---
type: item
id: anfs-05orl
title: "The updater as a Homebrew formula: release notifications offered, drain then install"
kind: plan
state: dropped
unit_id: 88snwjneq8
blocked_by_ids: [anfs-zv09d, anfs-x3638]
name: mammoth
created_at: "2026-12-29T05:40:01+08:00"
closed_at: "2026-12-29T11:01:19+08:00"
generated: {by: claude-code, at: "2026-12-29T05:39:53+08:00"}
---

# The updater as a Homebrew formula: release notifications offered, drain then install

**Needs the person:** 

The person (2026-12-29): when the updater (magma, anfs-zv09d; `~/anfs-updater` today) is fully baked, it installs as a Homebrew package. It is a service; on a Mac it offers to turn notifications on; with them on, a new anfs release notifies the person, who then updates; the update drains the running work, pauses, then installs.

What exists:

- The release check: lizard (anfs-x3638) decided the anfs/updates timer, the `update.available` host event, and `updates.notify` (default off, "Notify me"), sent through `anfs notify`, the one notifier, terminal-notifier preferred (anfs-5nld: osascript exits 0 while macOS hides it).
- The drain: alpha's `anfs service down --all --save` already pauses dispatch, waits for each host session (`agm session wait --timeout AGM_SAVE_WAIT`), records and stops them; `service up --saved` brings them back. magma's runner always ends with it.
- The formula's home: anfs/homebrew-tap (anfs, anfs-core, fleet today).

How macOS behaves: a launchd service never shows anything by itself, and macOS asks "allow notifications" only for an app bundle, at its first notification. Homebrew can't ask a question at install. So the offer is a command the formula's caveats name, which sends a test notification, and that test is what makes macOS ask. Linux: `notify-send`, no permission step.

## Questions

1. **A formula** `anfs-updater` in anfs/homebrew-tap, with a `service do` block: `brew services start anfs-updater` runs it (launchd on a Mac, systemd on Linux), replacing magma's ppm package and its own unit. It stays outside anfs's tree, so no move or upgrade of anfs touches it. Rec: yes.
2. **Turning notifications on**: `anfs-updater notify on|off|test` (writes `updates.notify` in machine.yml), named in the caveats after install; `on` sends a test so macOS asks; terminal-notifier a dependency of the formula. Rec: yes.
3. **What a release notification does**: says the version and the command; clicking it opens the ui's upgrade page (or a terminal with `anfs upgrade --now` typed, not run). It never starts an upgrade by itself. Rec: yes.
4. **The update**: `anfs upgrade --now` hands its plan to the updater: dispatch paused, running sessions waited for (up to AGM_SAVE_WAIT, `ANFS_AGM_SAVE_WAIT` after the renames; its default checked, 30 minutes the Rec), then saved and stopped; install; verify; `up --saved`, or rollback on a failed verify. Rec: yes.
5. **Told when it ends**: one notification when the upgrade ends (done, or rolled back, with the log's path). Rec: yes.
6. **The updater updating itself**: by `brew upgrade anfs-updater` only, never from inside its own run. Rec: yes.

## Log

### 2026-12-29

- state: draft → dropped (claude)
- Dropped (the person, 2026-12-29): no Homebrew formula; the updater stays a ppm package (anfs/updater), installed with every anfs by the system stack in the productionizing job; its notify ideas (on/off, a notice on release and at an upgrade's end, the drain) move to lizard (anfs-x3638), built in the same job.
- From the rename upgrade (2026-12-29): anfs service up says a service is up as soon as it runs, so a check right after it fails (the ui boots in seconds). service up, or the updater's verify, should wait for each service to be ready: the ui has /up (200 OK); anfsd and nats their own.
