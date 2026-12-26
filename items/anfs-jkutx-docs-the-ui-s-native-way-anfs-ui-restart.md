---
type: item
id: anfs-jkutx
title: "Docs: the ui's native way (anfs ui restart), not pcm build, up or down ui"
kind: task
state: done
unit: ui
alias: [citrus]
created: 2026-12-27
closed: 2026-12-27
generated: {by: claude-code, at: "2026-12-27T05:13:20+08:00"}
---

# Docs: the ui's native way (anfs ui restart), not pcm build, up or down ui

The ui runs natively since anfs-0ha10: the service `io.anfs.ui` (`anfs-ui __serve`, package
`packages/ui`; `anfs ui status|restart|logs`), the Roda app from `containers/ui`. The docs still
told agents to `pcm build ui`, `pcm up ui` and `pcm down ui`, and an agent was briefed from that.

To do: every doc that says so says the native way (`anfs ui restart`, `anfs ui status`,
`ANFS_UI_APP=<worktree>/containers/ui` for a job's copy, the settings anfs-ui's); a passage on
the container way says it is on hold. Tests of pcm's own handling of a ui container stay.

## Log

### 2026-12-27

- state: ready → done (claude-code)
- Docs say the native way (anfs ui restart, status); the container way on hold
  - kernel@952c4754: AGENTS.md (3), containers/ui/README.md (11), the anfs-ui-page skill, dsm's
    README, the dsm and dashboard-telemetry guides, config.ru's comment, fleet-ui's README (on
    hold, its pages anfs/fleet's plugin). Docs store: COMMANDS.md, dev-process/README.md.
  - Left: tests of pcm's handling of a ui container; history (reports, ROADMAP's done list,
    chorus.md, being retired); the container way's own files (compose.yml, kit.rb's non-native
    branch, stack.yml).
  - Still the container way's words in code, natively wrong (not docs: each a fix with its test):
    `Anfs::Bus::REINSTALL` (containers/ui/lib/anfs/bus_config.rb: "then pcm down ui && pcm up
    ui"), the toolkit's `restart_controller.js` after 3 minutes ("run pcm up ui ... pcm logs ui"),
    `views/help_pages.rb:120` (compose.yml mounts core's docs), the toolkit's stale.rb and
    markdown.rb comments. The toolkit's are the sdk's ui-kit, vendored.
  - Checks: tests/ownership.sh, layering.sh, calls.sh 0. No restart of the live ui.
