---
type: item
id: anfs-c1d9b
title: "Machine care in core: an upgrade policy in machine.yml, a timer, hooks for the layers"
kind: plan
state: ready
needs: person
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

### 2026-12-24

- Built (claude-code), CLI first, no ui: kernel branch `c1d9b` at 783cb892 (one commit off main
  94ae2cbd; not merged). `anfs upgrade` (lib/anfs/upgrade.sh): the check and what each thing
  brings, `-n` the plan, `--now`, `--tonight` once in the window, `--cancel`, `--policy` and
  `--set`; the events `upgrade.available`, `started`, `completed`, `failed`, `rolled-back`; the
  timer as the package anfs/updates (layer core); the before and after callbacks, with the anfs
  layer's hooks in anfs/agm (`agm __upgrade`). Docs: kernel AGENTS.md "Machine care",
  docs/guides/upgrades.md. Tests: packages/anfs/tests/upgrade.bats (15),
  packages/updates/tests/updates.bats (4), packages/agm/tests/upgrade.bats (7), one more in
  callbacks.bats; stubs for brew, git upstreams, launchctl, systemctl, anfsd, `anfs bus`.
- Claude's choice, not confirmed by the person: one command with flags (`--now`, `--tonight`,
  `--cancel`, `-n`, `--policy`, `--set KEY=VALUE`) rather than a group, so `anfs upgrade` alone
  is the check.
- Claude's choice, not confirmed by the person: the policy's defaults are `check: daily`,
  `download: false`, `window: "03:00"` (two hours; `HH:MM-HH:MM` for another span), `notify:
  true`; a value that is not valid, or an unknown key, is warned about and its default used.
- Claude's choice, not confirmed by the person: the check runs `brew update` (only when this
  user owns Homebrew) so the tap's new formula is seen; a download is `brew fetch` of anfs's
  formulas; the sources are fetched by `anfs source list --fetch`.
- Claude's choice, not confirmed by the person: the way back on a failure is automatic for what
  can go back: each source that moved back to its commit (its ref set back, or `git reset
  --keep` when it is clean, so every commit it had is still in it; one with changes of its own is
  kept and its command said), then each package whose version changed installed again (`ppm
  install -r`). Homebrew has no downgrade: a formula upgraded stays (the old kegs kept with
  `HOMEBREW_NO_INSTALL_CLEANUP`), and the source core stays at its tag with it.
- Claude's choice, not confirmed by the person: the timer runs every 15 minutes; a window
  missed (the machine asleep) moves to the next night instead of running at the wake.
- Claude's choice, not confirmed by the person: the events' subject is the host's short name
  (for the fleet ui), the run's id in their data; no `drained` event (agm's hook says it on its
  output).
- Claude's choice, not confirmed by the person: a before hook that fails stops the upgrade
  before anything changed; agm's drain waits for runs in state `working` only, at most
  `AGM_DRAIN_TIMEOUT` (1800 s); its after hook restarts anfsd only when the binary changed and
  the same process still runs (an upgrade that reinstalled anfs/anfsd restarted it already).
- Claude's choice, not confirmed by the person: anfs/updates is in no stack: a machine has the
  timer once `ppm install anfs/updates` is run.
- Finding: Homebrew's bash 5.3.20 on macOS segfaults (exit 139), in roughly one process in ten,
  in every subshell whose function unwinds a `local LC_ALL=C` when neither LANG nor LC_ALL is
  set: `$(anfs_version_cmp ...)` then answers nothing. That is every launchd agent's and systemd
  unit's environment (service.sh writes PATH, HOME and XDG only) and every `env -i` test.
  `anfs upgrade` exports `LANG=C` when none is set; the rest of core is not guarded (ppm's
  version checks, schedule.sh, the services' environment).
- Seen on main, not from this change: settings.bats 1 and 2 (undocumented settings),
  isolation.bats 9 and 10 (resolve.bats, scope.bats; cxm and tsm with no guard),
  tests/layering.bats 8, and `anfs tool check agm`'s help-levels (`-h` 43/40).
- Related: anfs-eg9ko (draft) plans a ui "automatic-upgrade switch"; this item's Decided says a
  machine never installs on its own.
- Merged (claude-code): kernel branch `c1d9b` rebased on main (904f6d16, the renames of
  anfs-mku3m, then 731f9019, the glossary) and fast-forwarded: kernel main at 853a8fcc, not
  pushed; the worktree and the branch removed. The conflict: packages/anfs/tests/upgrade.bats is
  packages/core/tests/upgrade.bats (its paths into packages/core); anfs/updates' tests link
  core's setup_suite.bash and load core's helpers; anfs/updates declares `depends: [anfs/core]`
  (layer core). Tests in a temp HOME: core upgrade.bats 15, updates.bats 4, agm upgrade.bats 7,
  callbacks.bats 19, service.bats 11, runs.bats 19, notify.bats 5, rpc-declared.bats 13, agm.bats
  27: 120 ok, 0 failed; `ppm validate` no fail (anfs/updates ok, core).
- On this Mac: `ppm upgrade -y` had nothing to upgrade (73 packages current: no version changed,
  so agm's install.sh did not run and `agm __upgrade` is not registered as an upgrade callback
  here); `ppm check` 240 of 240 ok; `anfs bus status` ok but post-merge core (failed at 066a667,
  2026-12-15, as before); `anfs upgrade -n` nothing to upgrade, as last fetched. anfs/updates
  not installed.
- Finding: this Mac's dispatch is not paused. It was found so before this merge changed
  anything. anfsd's log still shows the pause by hand (since 2026-12-16) at
  2026-12-23T01:25Z and no pause from 02:14Z on; at 01:52Z (09:52 local) a help sweep of agm's
  commands ran `agm pause`, `agm resume -h` then a bare `agm resume` on the real state (the log:
  bare `agm up` and `agm down` too, around 01:51Z). Not paused again by Claude.

**Needs the person:** should anfs/updates be in the system stack, so every new machine has the
timer (told what is ready, never installed unasked), or stay opt-in (`ppm install
anfs/updates`)? And should the bash segfault be filed (`anfs bug`) with the fix in core: LANG
in the services' environment (service.sh) and in the test helpers?
And should this Mac's dispatch be paused again (`agm pause`), and the sweep that ran a bare
`agm resume` (`anfs tool check agm`'s help levels, it seems) be filed (`anfs bug`)?
