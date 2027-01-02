---
type: item
id: anfs-jkutx
title: "Docs: the ui's native way (anfs ui restart), not pcm build, up or down ui"
kind: task
state: done
unit_id: 8mw2aomzbf
name: citrus
created_at: "2026-12-27T05:14:54+08:00"
closed_at: "2026-12-27T05:14:54+08:00"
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

- The toolkit's failure page and comments say the native way
  - sdk@65040a1: Views::Failure's missing gem is the config's new rebuild_command (natively
    restart_command, anfs ui restart; a container's pcm build and up), the view names no pcm;
    stale.rb's and markdown.rb's comments say the native way. test/views/failure_test.rb checks the
    page's text natively (no pcm) and in a container.
  - kernel@2f770fc6: the ui-kit vendored again (ui, fleet-ui).
  - Tests: ui-kit 103 runs, 4 F 1 E (known on main); ui 399 runs, 3 F (known on main); RuboCop: only
    offenses outside these files; ownership, layering, calls 0. anfs ui restart: /rws 200.
  - Left: nothing of the item; the container way's own files stay on hold.
- The pcm words in code: the bus-broken message, Help's missing docs, the Restart's late line
  - sdk@d6786c8: the stale banner gives the restart controller its late words
    (Views::StaleBanner.late: the config's restart_command and new logs_command, logs_says) and its
    wait (restart_wait: 60 s native, 180 s a container's down and up); once late the page keeps
    asking and reloads when the app answers (a start that installs its bundle is slow). The poll's
    decision is public/restart.js, tested under node; the banner's words by a ui-kit Minitest.
  - kernel@1c647800: Anfs::Bus::REINSTALL says reinstall anfs/nats, the ui looks again every minute
    (it reads the password at each connect); Help's missing docs say the docs/ of the source its
    app is in (anfs ui status: app); kit.rb's native logs_says "anfs ui logs"; the ui-kit vendored
    again (ui, fleet-ui). Tests: ui 399 runs, the 3 known fails of main; ui-kit 4 F, 1 E known;
    ownership, layering, calls 0. anfs ui restart: /help 200, / its 302 to the home page (200).
  - Left: views/failure.rb's "pcm build ui && pcm up ui" (the toolkit's failure page), stale.rb's
    and markdown.rb's comments.
- state: ready → done (claude-code)
- Docs say the native way (anfs ui restart, status); the container way on hold
  - kernel@952c4754: AGENTS.md (3), containers/ui/README.md (11), the anfs-ui-page skill, dsm's
    README, the dsm and dashboard-telemetry guides, config.ru's comment, fleet-ui's README (on
    hold, its pages anfs/fleet's plugin). Docs store: COMMANDS.md, records/faf5g68iqu-readme.md.
  - Left: tests of pcm's handling of a ui container; history (reports, ROADMAP's done list,
    chorus.md, being retired); the container way's own files (compose.yml, kit.rb's non-native
    branch, stack.yml).
  - Still the container way's words in code, natively wrong (not docs: each a fix with its test):
    `Anfs::Bus::REINSTALL` (containers/ui/lib/anfs/bus_config.rb: "then pcm down ui && pcm up
    ui"), the toolkit's `restart_controller.js` after 3 minutes ("run pcm up ui ... pcm logs ui"),
    `views/help_pages.rb:120` (compose.yml mounts core's docs), the toolkit's stale.rb and
    markdown.rb comments. The toolkit's are the sdk's ui-kit, vendored.
  - Checks: tests/ownership.sh, layering.sh, calls.sh 0. No restart of the live ui.
