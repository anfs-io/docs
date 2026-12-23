---
type: item
id: anfs-c1d9b
title: "Machine care in core: an upgrade policy in machine.yml, a timer, hooks for the layers"
kind: plan
state: ready
unit: setup
after: [anfs-k61py]
created: 2026-12-23
generated: {by: claude-code, at: "2026-12-23T22:50:31+08:00"}
---

# Machine care in core: an upgrade policy in machine.yml, a timer, hooks for the layers


After the 0.51.0 release. Raised by the person (2026-12-23): watching over the system is the
host's responsibility, not an organisation's, and a machine with anfs alone (no fleet) needs it
too. Its fleet half: anfs-ewjz8.

## Proposal (Claude's)

Core owns the care of a machine, each layer adding its part, because a machine with core alone
(ppm for a person's own packages) needs upgrades too.

- core: the policy and the sequence. The policy in `machine.yml` (core's file of the machine):
  watch or not, automatic or ask first, a window (`daily 03:00`, weekly, monthly), whether to tell
  the person first. A timer (launchd, systemd) runs `anfs upgrade` in the window: check the
  sources and the tap; `brew upgrade` of anfs's formulas, `anfs source update`, `ppm upgrade`;
  a health check; on a failure, the way back, said and recorded. The timer is a package of its
  own (e.g. `anfs/maintenance`): shown in the plan, undone by its remove (kernel AGENTS.md "Every
  change to the machine is shown and reversible").
- Core names nothing above it: the sequence offers before and after hooks (core's callbacks
  between tools, lib/anfs/callbacks.sh).
- anfs: the drain and the record. Its before hook `agm pause`, then waits for the work running
  to finish (a timeout); its after hook restarts anfsd and `agm resume`, only when it made the
  pause (a pause the person made stays: this Mac's dispatch, paused by hand since 2026-12-16).
  Each step an event (`upgrade.started`, `drained`, `completed`, `failed`, `rolled-back`,
  with timings): the telemetry.
- With fleet, the same `machine.yml` is the node's entry (`fleet join` adopts it), so the same
  keys are set in the organisation's source: anfs-ewjz8.
- The base is deterministic, a timer, no model: a machine with core alone has no agent. A later
  anfs addition: an agent that looks into a failed upgrade and files `anfs bug`.

**Decided:** (the person, 2026-12-23) core owns machine care, with hooks for the layers above;
the policy lives in `machine.yml` (core's file of the machine); a new machine never installs on
its own: it behaves like macOS, telling the person an update is ready (and what it brings),
downloading it ahead when the policy allows, and installing only when the person says (now, or in
the window tonight). The ui's part of it: anfs-0ha10's core pages (the machine, its updates),
calling `anfs upgrade` through RPC (CLI first).

## Log

### 2026-12-23

- state: draft → ready (claude-code)
