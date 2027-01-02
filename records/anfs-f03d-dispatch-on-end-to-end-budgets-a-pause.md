---
type: item
id: anfs-f03d
title: "dispatch on, end to end: budgets, a pause flag, a breaker, TRACEPARENT, systemd units"
kind: plan
state: ready
unit_id: 4oxn1ouk65
blocked_by_ids: [anfs-6gjf]
needs: person
repo_names: [runtime, kernel]
name: outback
created_at: "2026-12-17T00:28:15+08:00"
generated: {by: claude-code, at: "2026-12-17T00:15:33+08:00"}
---

# dispatch on, end to end: budgets, a pause flag, a breaker, TRACEPARENT, systemd units

The base for always-on agents ([anfs-xfuc](anfs-xfuc-always-on-agents-per-host-a-resident.md))
and the operations pilot (anfs-ytez): dispatch (anfsd starting an agent run from a bus event)
working end to end, with the spend guards [anfs-3cvx](anfs-3cvx-survey-off-the-shelf-agent-message-bus.md)
decided (7: budgets in anfsd, a daily ceiling, a pause flag, a breaker; 6: `traceparent` passed;
4: Linux runs as transient units; 2: A2A state names). Built on
[anfs-ahq1](anfs-ahq1-dispatch.md) and [anfs-g47v](anfs-g47v-safe.md).

## Spec

### Why dispatch did not work on mbp2 (2026-12-17, read-only)

`anfs bus status`: `dispatch fail 0 rules loaded, 0 disabled, 2 invalid`; `anfs agents ls --all`:
no run ever; anfsd's log since 2026-12-15: `rule anfs-dev/fix-core-report invalid, not loaded:
job: needs anfs work, which is not installed (ppm install anfs-dev/dev)` (and fix-stack-report).

- **The rules are right.** With an `anfs-work` on PATH, `anfsd rules --json
  ~/spaces/anfs-dev/space.yml` gives both `ok`. They are `enabled` (the `enabled: false` of 02d is
  gone): installing anfs-dev/dev on this host would start real, paid runs at once (up to
  `budget_usd: 10` each), with no daily ceiling or pause.
- **The host lacks the package**: anfs-dev/dev (which ships `anfs-work`) is not installed; the
  anfs-dev source is inactive here since the reinstall (`anfs src ls`: active false). Also seen:
  core/ppm is recorded installed but `~/.local/bin/ppm` is missing (`anfs package ls`: "ppm is not
  installed"), which would stop the `ppm install` the hint names and anfsd's install step.
- **The validator's side** (fixed here): a program missing from the host made a valid rule
  `invalid` and the bus `fail`, the same as a rule wrong in itself. It is now `unavailable`, with
  what to install; `anfs bus status` says `unavailable` with the reason.
- **Docs gap** (fixed here): core AGENTS.md listed "`job:` without `anfs work`" among the
  refused rules; it now says `unavailable` and that anfs-dev/dev is what a `job:` needs.

No space's files were changed.

### Scope (the coordinator, 2026-12-17)

anfs-m2a6 may move dispatch *rules* (policy) to agm while the mechanism stays in anfs. So the
`dispatch:` format is not redesigned nor moved here; the mechanism stays independent of where
rules are read from: the one seam is `dispatch.Dispatcher.Load` (`func(ctx) ([]*space.Space,
error)`, today `wsm ls --json` + each `space.yml`); an agm loader would be another function
there. Budgets, pause, breaker, units and the trace live in the supervisor and read nothing of
the rules' source.

### Gaps (to "dispatch on")

1. Host: anfs-dev/dev not installed, the anfs-dev source inactive; `~/.local/bin/ppm` missing (the
   person; see Needs below).
2. A missing program reported as an invalid rule (done, slice 1).
3. No spend guard beyond claude's own `--max-budget-usd` per process: no sum per event across
   retries and redispatches, no daily ceiling, no pause, no breaker (done, slice 1).
4. The event's `traceparent` did not reach the run (done, slice 1).
5. Linux runs were process groups, not units (done as opt-in `ANFSD_RUN_UNITS=systemd`, slice 1;
   never run on a Linux host).
6. No hermetic check that `anfs agents ls/show/logs` show a run anfsd made (done, slice 1: the
   runtime e2e with `ANFS_CORE_LIB`).
7. No real run has ever been seen: claude under launchd, its login, the settings file loading (the
   smoke test below).
8. The release: hosts run anfsd v0.6.1 (core's pins); slice 1 is v0.7.0 in the CHANGELOG, untagged.

### Acceptance (slice 1)

- When a rule's harness or `anfs work` is missing, `anfsd rules` shall say `unavailable` with what
  to install, and `anfs bus status` `unavailable`, not `fail ... invalid`.
- When `~/.local/state/anfsd/paused` exists, anfsd shall start no run; queued runs wait; `anfs
  agents resume` starts them.
- After `ANFSD_BREAKER` runs fail in a row, anfsd shall write the pause flag.
- A run whose event's runs spent its `budget_usd` shall be rejected `budget`; a run shall get the
  rest as `--max-budget-usd`; an unknown cost counts as the whole allowance.
- No run shall start that would take the host's 24 h spend (with working runs' allowances) over
  `ANFSD_DAILY_USD`.
- An event's `traceparent` shall reach the run as `TRACEPARENT`.
- With `ANFSD_RUN_UNITS=systemd`, a run shall be `systemd-run --user --wait
  --unit=anfs-run-<id>.service`, killed through `systemctl --user kill`.
- A `report.filed` line in a temp spool, a temp NATS, the built anfsd and the stub harness give
  `run.submitted/working/completed` on the bus, and core's `anfs agents ls/show/logs` show the run.

## Plan

Slices, each landable alone:

1. **Mechanism** (this one; runtime v0.7.0, core/anfsd 0.9.0): the above.
2. **First real run, by the person**: build anfsd from the merge (ANFSD_BIN) or tag v0.7.0 and pin
   it; fix the host (activate anfs-dev, `ppm install anfs-dev/dev`, the ppm link); then the smoke
   test (Needs below). Expect to correct the claude row from what it shows.
3. **Visibility**: a `dispatch.paused`/`dispatch.resumed` event (anfs-io/events registry) so the
   notify sink and the coordinator see a breaker trip; `run.*` events carry the trigger's
   `traceparent`; `anfs agents ls` shows `cost_usd`; `anfs bus status` shows the day's spend
   against the ceiling (needs anfsd to write it: a small `dispatch.json` like `podman.json`).
4. **Units on a host** (with anfs-xfuc): run `ANFSD_RUN_UNITS=systemd` on a Debian VM, then make
   it Linux's default; caps (`MemoryMax`, `CPUQuota`, `TasksMax`) per role; adoption by unit name
   (`systemctl --user list-units 'anfs-run-*'`) instead of the client's pid; the system service
   under `anfs-agent`.
5. **Policy**: a budget required for claude rules when a ceiling is on (today a rule without
   `budget_usd` spends unreserved); per-rule pause; breaker per rule and half-open (after the
   pilot shows the need: don't over-build).

## Tasks

- [x] T001 diagnose on mbp2 (read-only), item filed
- [x] T002 `unavailable` status (runtime space, dispatch, match; core bus status, AGENTS.md)
- [x] T003 pause flag, breaker, budget per event, daily ceiling (runtime supervise/guard.go; core anfs agents pause|resume|status)
- [x] T004 TRACEPARENT/TRACESTATE to the run
- [x] T005 systemd units, opt-in (supervise/units.go, fakes, core's stop on a unit)
- [x] T006 e2e: stub run through a temp bus, shown by core's anfs agents
- [x] T007 the person: the host fixed and the real smoke test (passed: run db010bb4, Log)
- [x] T009 a run's tools declared (tools:, read-only default, other harnesses unavailable); SPENT
  in `anfs agents ls/show`, the 24 h spend in `anfs bus status` (part of slice 3)
- [ ] T010 the person: `tools:` in anfs-dev's space.yml, then anfsd v0.8.0 (Needs below)
- [ ] T008 slices 3 (the rest: dispatch.paused/resumed, run.* with traceparent) to 5

**Needs the person:** give the anfs-dev rules their tools, then run anfsd v0.8.0. From v0.8.0 a
rule with no `tools:` runs read-only (Read Grep Glob): fix-core-report and fix-stack-report could
not edit, test or commit. (1) Add the proposed `tools:` (Log, 2026-12-17, slice 2) to the
`maintainer` role in ~/spaces/anfs-dev/space.yml, or a narrower set. (2) Rebuild anfsd from runtime
main (`go build -o ~/.local/share/anfsd/dev/anfsd ./cmd/anfsd` in runtime/go), `anfs bus restart
anfsd`; `anfs agents rules anfs-dev` shows both `ok` with their TOOLS; `anfs bus status`'s dispatch
row the 24 h spend against the ceiling. (3) `anfs agents resume` when you want dispatch on (it is
paused since the smoke run).

## Log

### 2026-12-17

`anfs work` is core/anfs's now (anfs-7834: core@a2ec2cb, anfs-dev@ef0175b): a host with core/anfs
0.41.0 has `anfs-work` on anfsd's PATH, so the anfs-dev rules are `ok` with no anfs-dev/dev
(checked with `anfsd rules` in a temp HOME). Step (1) of the person's needs no longer needs
anfs-dev/dev for dispatch. anfsd's reason text still names it: anfs-7vre.

Slice 1 landed (fast-forward, not pushed): runtime@46a7ae4 (anfsd v0.7.0 in CHANGELOG, untagged),
core@01a3d13 (core/anfsd 0.9.0; live on mbp2 through the linked source, but the installed anfsd is
still v0.6.1, so `anfs bus status` keeps saying `2 invalid` until anfsd is rebuilt).

- Tests (temp HOME, XDG inside; stub harness, fake systemd-run/systemctl, no model): runtime `go
  test ./internal/... ./cmd/...` ok; `bats -f 'dispatch: a report' go/test/e2e.bats` with
  `ANFS_CORE_LIB` ok (real nats-server on a random port, the built anfsd, the stub run through
  the bus, core's `anfs agents ls/show/logs` on it); core `agents.bats` 17/17, `bus.bats` ok,
  `anfsd.bats`'s settings test ok.
- Pre-existing, not this slice: core `anfsd.bats` tests 1-6 fail on main too (they expect pins
  v0.5.0; pins.yml is at v0.6.1).
- Decisions: an unknown cost counts as the run's whole allowance; the ceiling reserves working
  runs' allowances; the breaker counts exit, timeout, spawn and job failures host-wide and pauses
  (no half-open); units are opt-in until run on a Linux host; no new event types (slice 3).
- 2026-12-17, **the first real dispatched run: pass** (mbp2, the person approved). anfsd built from
  runtime 46a7ae4 (`ANFSD_BIN=~/.local/share/anfsd/dev/anfsd`, until v0.7.0 is tagged and pinned),
  paused first, `ANFSD_DAILY_USD=1` for the run; a scratch space rjayroach/smoke with one rule
  (`smoke.requested` → probe, claude, `job: none`, 0.50 USD). Run db010bb4: started 9 ms after the
  event, completed in 3.3 s, exit 0, answer `ok`, claude-opus-5-5, **$0.093**. Then the space
  removed, the ceiling back to the default, **dispatch left paused**. Seen: `anfs agents ls` shows
  `-` for spend (slice 2); claude warns its permission mode is forced to default because
  `CLAUDE_CODE_SUBPROCESS_ENV_SCRUB` is set (declare `allowedTools` per action level: the survey's
  "level = the tools a run gets").

Slice 2, a run's tools (landed, not pushed): runtime@9423365 (anfsd v0.8.0 in CHANGELOG, untagged),
core@102ebcd (core/anfsd 0.11.0). anfs-3cvx decision 3: the action level is the tool set.

- **space.yml**: `tools:` and `disallowed_tools:` on a role or a rule, Claude Code's permission
  rules (`Read`, `Edit`, `Bash(git commit:*)`); the rule's replace the role's whole; the file tools
  (Read Grep Glob Edit Write NotebookEdit) bare, refused with a path (access: and the job give
  theirs); `dangerously`/`bypassPermissions` refused. **Undeclared: `Read Grep Glob`**, no shell,
  no edit. A run publishes nothing itself (no publish CLI exists; anfsd says `run.*`, and a run's
  own events come from the anfs tools its Bash rules allow), so the default has no Bash.
- **Flags** (claude 2.1.347): `--tools <names>` (only those exist for the run), `--allowedTools
  <rules>` (one argument each; the file tools approved per path in the settings: Read on the read
  paths, Edit/Write on the write paths, only when declared), `--disallowedTools`,
  `--permission-mode manual --permission-prompts none` (nobody answers: what is not approved is
  denied, never asked), anfsd's `harness.Denied` still in the settings' deny. Never
  `--dangerously-skip-permissions`. opencode, pi and antigravity rules are `unavailable` ("cannot
  be held to a tool set"): their `unenforced`/`partial` no longer happen.
- **The warning's cause**: anfsd itself sets `CLAUDE_CODE_SUBPROCESS_ENV_SCRUB=1` in the run
  (harness/claude.go, 02d: strips the credential from every subprocess). Claude Code 2.1.3xx treats
  that as claude-code-action's `allowed_non_write_users` hardening: a *requested* permission mode
  (`--permission-mode dontAsk`) is forced back to default with the warning, and the settings'
  `defaultMode` is ignored silently. Checked against the binary with a dead API endpoint (no model
  call): `--allowedTools` does **not** silence it; asking for no other mode does (manual, or none),
  and under -p default/manual already denies what needs approval. So anfsd keeps the scrub and no
  longer asks for dontAsk: the same refusal, no warning, `permissionMode: default` in the init
  event, its `tools` list exactly the declared names.
- **Spend**: anfsd writes `~/.local/state/anfsd/dispatch.json` (`day_usd`, `reserved_usd`,
  `ceiling_usd`, `at`) at start, when a run starts and when one is charged. `anfs agents ls` has
  SPENT (the record's `cost_usd`; `~` estimated, `<0.01`, `-`), `show` a spent field; `anfs bus
  status`'s dispatch row ends `0.09 of 20.00 USD spent in 24 h[, N held by working runs]` (the
  spend summed from the records, so current with anfsd down; the ceiling and held from
  dispatch.json). `anfs agents rules` has TOOLS (`(default)` after the read-only set).
- Tests (temp HOME, XDG inside; stub harness; no model): runtime `go test ./internal/...
  ./cmd/...` ok (internal/land failed once under the full run, passed twice alone: flaky, not
  touched here); `ANFS_CORE_LIB=<core> bats go/test/e2e.bats` 7/7; core `agents.bats` 19/19,
  `bus.bats` 22/22, `inbox.bats` + `anfsd.bats` ok; shellcheck: nothing new.
- Not done (outside the slice, core's root docs another agent was changing): core AGENTS.md still
  lists `unenforced`/`partial` and `RULE STATUS SPACE ON AS HARNESS` for `anfs agents rules`.
- **Proposed tools for fix-core-report and fix-stack-report** (on the `maintainer` role; the
  person's to apply): what report-filed.md needs (read, edit in the job, `anfs report show`, tests
  through `anfs work run`, commit on the job's branch), nothing that pushes, merges, installs or
  touches outside the job:

  ```yaml
  maintainer: {harness: claude, concurrency: 1, budget_usd: 10,
    tools: [Read, Grep, Glob, Edit, Write,
            "Bash(anfs report show:*)", "Bash(anfs work run:*)",
            "Bash(git status:*)", "Bash(git diff:*)", "Bash(git log:*)", "Bash(git show:*)",
            "Bash(git add:*)", "Bash(git commit:*)"]}
  ```

  Edit/Write reach only the write paths (the job, its TMPDIR, access:'s); merge, install and close
  stay anfsd's on an approval. Caveats: `anfs work run <job> <repo> -- <cmd>` runs any command in the
  job, so its limit is the sandbox (writes in the job and TMPDIR, no network, no secrets), not the
  rule; the git rules match `git commit ...` (and `cd core && git commit`), not `git -C core
  commit`, which the prompt or the footer should then say; `git -C <repo> push` would slip past the
  `Bash(git push:*)` deny (no network in the sandbox stops it): a follow-up for anfsd's Denied.
