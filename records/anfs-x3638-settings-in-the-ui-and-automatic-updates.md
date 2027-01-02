---
type: item
id: anfs-x3638
title: "Keeping a host up to date: anfs upgrade, its settings in machine.yml, timer, layers' hooks, ui page"
kind: plan
state: done
unit_id: 8mw2aomzbf
created_at: "2026-12-20T10:29:09+08:00"
closed_at: "2026-12-29T13:09:26+08:00"
generated: {by: claude-code, at: "2026-12-20T10:25:48+08:00"}
tags: [fleet]
name: lizard
refs: [anfs-lje1i, anfs-zpilh, anfs-dd5r, anfs-hgiui, anfs-ewjz8, anfs-0ha10, anfs-eg9ko]
---

# Keeping a host up to date: anfs upgrade, its settings in machine.yml, timer, layers' hooks, ui page

Two requests, one design (the person merged them, 2026-12-25):

- The person (2026-12-20): an About/Settings page in the ui, like Apple's (rows with on/off
  toggles): the version running, automatic updates on/off, run the development branch yes/no.
  Updates means anfs core and its dependencies (the lockstep release, anfs-lje1i), as phone apps
  do: a check every so often, a note when an update exists, and Install: now or tonight, as macOS
  does.
- The person (2026-12-23, in anfs-c1d9b, now this item's `aka`): watching over the system is the
  host's responsibility, not an organisation's, and a host with core alone (no agents, no fleet)
  needs it too. Core owns it; the layers above add their part through hooks. Its fleet half:
  anfs-ewjz8, after this.

What anfs had on 2026-12-20, and what macOS, Homebrew, unattended-upgrades, Tailscale and Docker
Desktop do: the research attachment,
[anfs-x3638-settings-in-the-ui-and-automatic-updates.research.md](anfs-x3638-settings-in-the-ui-and-automatic-updates.research.md).
Since then 0.50.0 and 0.51.0 shipped (sources' `ref:`, `vrm freeze`), and anfs-c1d9b's CLI was
built on kernel main (853a8fcc, after v0.51.0: it ships with the next release). The design below
is written on what is built; its earlier `anfs update` command and `ANFS_UPDATE_*` settings are
gone in favour of `anfs upgrade` and machine.yml's `updates:`.

## The rules it follows

- CLI first: the command is built and tested before its page; the ui only calls it through RPC,
  read and write methods with their grants (this space's AGENTS.md).
- Every change to the machine is shown and reversible: the timer is a package (anfs/updates), and
  `-n` gives the plan in rows (anfs-d955c; the rows' shape is anfs-gptfs's Q11 to Q14, proposed).
- Core names nothing above it: the layers' parts are callbacks; a service learns what it needs
  through the bus, never by calling a tool (anfs-1e99h).
- Nothing in production and no stopgaps: no "still read" window for an old shape, no shim kept
  until its replacement lands; the person's hosts move by commands the person runs.
- Versions move at the release only (`vrm freeze`): main carries the last release's version, so
  edge is measured in commits behind, not in a `-dev.N`.

## Recommended default (decided 2026-12-25)

The check on, installing asks, the OS notification off. A fresh host has the timer (anfs/updates
in the system stack), checks daily, and shows what is ready in the ui (the logo's dot, a banner);
nothing is installed until the person says (Install now, or Tonight). Install automatically
(tonight, unattended, never now) is a per-host opt-in. A failed upgrade puts back what it can and
always shows in the ui. This is macOS's split (check and download on; what restarts asks) and
Tailscale's (auto-install opt-in per device).

## The design

### 1. The command: `anfs upgrade` (core, lib/anfs/upgrade.sh; built)

- What is ready and what each brings: anfs itself (Homebrew's tap after `brew update`, by its
  owner only, or a checkout's upstream; the release's notes), each source behind its upstream (the
  commits' subjects), and the packages and the software they brought that `ppm upgrade -n` would
  bring. Software no package brought is never touched. A set not said before is
  `upgrade.available`.
- `--now` runs the sequence (4); `--tonight` schedules it once in the window, `--cancel` drops
  that; `-n` is the plan from what is known. Its shape under the command grammar: Q1.
- State in `$ANFS_STATE_HOME/upgrade/`: `checked`, `ready.tsv`, `available`, `scheduled`,
  `before.tsv`, `last.json`, `lock` (one upgrade at a time; a tick during one does nothing).
- Events in the machine scope, the host's short name the subject: `upgrade.available`,
  `upgrade.started`, `upgrade.completed`, `upgrade.failed`, `upgrade.rolled-back`.

### 2. The settings: `updates:` in machine.yml (built, two changes decided)

The host's file, `~/.config/anfs/machine.yml`, merged over core's defaults through layers.sh
(anfs-c1d9b's Decided: machine.yml, not anfs.env). Each key optional; read today with
`anfs upgrade --policy` (each value's layer), written with `--set KEY=VALUE` (their names: Q1).

| Key | Values | Default | Settings row |
| --- | --- | --- | --- |
| `check` | `never`, `hourly`, `daily`, `weekly`, or a schedule.sh schedule | `daily` | Automatic updates (off is `never`) |
| `download` | `brew fetch` of anfs's formulas ahead | `false` | Download ahead |
| `install` | `ask`, `tonight` (unattended, after the before hooks; never now) | `ask` | Install automatically (tonight) |
| `window` | `HH:MM` (two hours) or `HH:MM-HH:MM`, local | `03:00` | Quiet hours (Q6) |
| `notify` | `anfs notify` when a new set is ready and when a scheduled upgrade ends | `false` | Notify me |

To build: `install` (decided 2026-12-25; today no key installs unasked), and `notify`'s default
`false` (decided 2026-12-25; built `true`). A value not valid, or an unknown key, is warned about
and its default used; with the validate family (anfs-g2buy, decided) it is a row of `anfs
validate config` as well. The OS note is this host's switch, not a space's `rules:`: an update is
the host's, and no space's rules can reach it (decided 2026-12-25).

### 3. The timer: anfs/updates (layer core; built)

A package of its own, shown in the plan and undone by its remove: a launchd agent
(`StartInterval`) or a oneshot systemd user service and its `.timer` (service.sh's timers), every
15 minutes running `anfs __upgrade_tick`: an upgrade scheduled for the window runs when the
window has come (one missed, the host asleep, moves to the next night: Q6); else the check when
`check:` is due, the download when allowed, and the person told when the set is new. With
`install: tonight`, the tick schedules a new set for the window itself. Its remove takes the timer
away and drops a scheduled upgrade; `--tonight` is refused without it (69, `next: ppm install
anfs/updates`). The check off is `check: never`: the timer stays, so a scheduled upgrade still
runs.

To build (decided 2026-12-25): anfs/updates joins the system stack, so a fresh host has it; the
stack's comment ("no background process") becomes "one timer, anfs/updates".

### 4. The sequence and the layers' hooks (built)

1. `upgrade.started`: the event, then the callback, the layers' before hooks; one that fails
   stops the upgrade before anything changed.
2. Homebrew: anfs's formulas where anfs is Homebrew's (the old kegs kept with
   `HOMEBREW_NO_INSTALL_CLEANUP`), then the source anfs/kernel moved to the new tag when it
   follows one; skipped from a checkout.
3. `anfs source update`.
4. `ppm upgrade`, its rows nested under the upgrade's (anfs-gptfs's Q14).
5. Health: anfs, ppm and stm run, anfs not older; to become `anfs validate installed`
   (anfs-g2buy, decided).
6. The outcome, event then callback: `upgrade.completed`, `upgrade.failed` or
   `upgrade.rolled-back`.

The way back on a failure: each source that moved goes back to its commit (its ref set back, or
`git reset --keep` when clean; one with changes of its own is kept and its command said), then
each package whose version changed is installed again (`ppm install -r`). Homebrew cannot
downgrade: an upgraded formula stays, and anfs/kernel's source with it at its tag. What went back
and what stayed is said, recorded (`last.json`'s `way_back`) and in the event's data; what
stayed is the `next:` lines. The person's repos are never migrated by an upgrade: `wsm migrate`
and `dsm migrate` come out as `next:` lines the person runs (decided below).

The layers' hooks. Core names nothing above it (callbacks.sh). The agent layer's are anfs/agm's
(`agm __upgrade`, registered by its install.sh): before, dispatch paused unless it is already,
then a wait for the runs working to end (`AGM_DRAIN_TIMEOUT`, 30 minutes; still working: the
hook fails, so nothing changes); after, anfsd restarted when its binary changed and nothing
restarted it, and dispatch resumed only when the before hook paused it (a pause the person made
stays). The hook calls agm's commands; once anfs-1e99h's design lands they reach anfsd as
requests on the bus (`dispatch.pause.requested`) and reads over request/reply, with no change to
the hook's contract. What core cannot see (an open terminal, a harness's session with no lease) is
a layer's before hook that fails: no busy-probe contract of its own (the 2026-12-20 design's
`meta: {busy:}` goes).

### 5. The ui: core's plugin page (anfs-0ha10)

Core's plugin for the host's management (anfs-0ha10's Decided, 2026-12-23: core adds plugins for
what it owns, among them the node's machine.yml and its updates; the app native, restarting
in-process). Phone first, as iOS Settings: grouped rows (a small shared part,
`Views::SettingsGroup`, a titled card of rows on `RubyUI::Switch`), each toggle a form that works
without JS (same origin, CSRF, a viewer who may act), a Stimulus controller posting it at once and
showing the row's error (rpc's `error`, or 77's "run this in a terminal").

```
About
  anfs                         0.51.0 · stable  ›
  Host                                    node2
Software Update
  Status          Up to date · checked 2 h ago  ›   (Check now; the last run's rows)
  Automatic updates                       [ on ]    updates.check
  Download ahead                          [off ]    updates.download
  Install automatically (tonight)         [off ]    updates.install
  Quiet hours                       03:00–05:00  ›  updates.window
  Notify me                               [off ]    updates.notify
  Development branch (main)               [off ]    anfs/kernel's ref:
```

- Reads, grant read: what is ready and the settings. Today there is no read for "ready"
  (anfs-0ha10's updates tile uses ppm.list's outdated rows, since `anfs upgrade` is a write): Q1
  gives it one. Writes, grant write: the settings, and Install now, Tonight and Cancel, the upgrade
  run detached as Restart is (anfs-zpilh), the page following its rows and reloading when the app
  answers again.
- When a set is ready: Status reads "0.52.0 is available" with Install now and Tonight under it;
  the logo carries a dot; a banner on every page ("anfs 0.52.0 is available · Install now ·
  Tonight · Later"; Later hides it until the next set). The `upgrade.*` events on the bus refresh
  it; scheduled, it reads "Installs tonight at 03:00 · Cancel".
- Development branch: `anfs source set anfs/kernel ref ''` (edge, its default branch) or `anfs
  source set anfs/kernel ref v<latest>` (stable); the row reads `anfs source show anfs/kernel
  --json`'s ref. Turning it off is Q7. The channel questions (a `stable` branch vrm moves, where a
  host's pins live) are anfs-eg9ko's; the row follows its answers.
- Later rows, the same pattern: `ANFS_NOTIFY`, `ANFS_EVENTS`, `ANFS_HOST` (read-only once on a
  bus).

### 6. Several hosts

Each host's settings are its own (its machine.yml), as Tailscale's: the hub never flips another
host's. A fleet's upgrades are anfs-ewjz8's (decided 2026-12-23: no automatic canary or
staggering; a release says whether it is breaking; a breaking one is upgraded together, after a
stand-down the fleet's manager sends). node2, bp1 and Sapphire reach the first release carrying
`anfs upgrade` by the commands the person runs on each; from then each keeps itself by its own
settings.

## Steps, smallest first

Built (anfs-c1d9b, kernel main 853a8fcc): the command, the keys `check`, `download`, `window`,
`notify`, the timer's package, the sequence, the way back, agm's hooks, the events; docs in kernel
AGENTS.md "Machine care" and docs/guides/upgrades.md; tests in packages/core/tests/upgrade.bats,
packages/updates/tests/updates.bats, packages/agm/tests/upgrade.bats.

The CLI next:

1. The command's shape and the read the ui needs (Q1); its `-n` and run as rows when anfs-gptfs is
   decided.
2. The decided defaults: `notify: false`; the key `install: ask|tonight`; anfs/updates in the
   system stack.
3. A failed or rolled-back upgrade always tells; a busy host (Q5); health as `anfs validate
   installed`.
4. The bash fault's fix (Q3).

Then the ui:

5. Core's plugin page: About, Status, Automatic updates, Install now, Tonight, Cancel; the logo's
   dot and the banner; specs and the headless Chrome check at 1440x900 and 390x844.
6. The other rows: Download ahead, Install automatically, Quiet hours, Notify me.
7. Development branch (Q7, with anfs-eg9ko's answers).
8. More rows: `ANFS_NOTIFY`, `ANFS_EVENTS`, `ANFS_HOST`.

Then the fleet: anfs-ewjz8.

## Plan

Every question answered (2026-12-29); built in the job `updater-prod` (kernel), after linden
(anfs-3zpg1) on the same branch, not merged until the person's go (it changes the live installs).
CLI first, then the page; each step its undo (the commit reverted; a setting back to its default
with `anfs updates set KEY=`), its tests, and the smoke in a temp HOME with fakes (brew, git,
launchctl, systemctl, terminal-notifier first on PATH).

How a release is seen today, without the manifest (anfs-lje1i, a draft): on a host whose anfs is
Homebrew's, the tap's formula version after `brew update` (`ppm_anfs_available`), and the source
anfs/kernel moved to its tag; on a checkout, the upstream's `distro/lib/anfs/VERSION` after a
fetch, and the newest `v*` tag on the core source's remote for a host off the development branch;
the notes are `docs/releases/<major>-<minor>.md` at that tag. The manifest later replaces both
reads behind the same row; `vrm` is the release manager's, never a host's.

1. The command's shape (Q1): `anfs upgrade -n` is what is ready from the last check, rows of
   THING CHANGE STATUS DETAIL (`--fetch` checks first), the ui's read; `anfs upgrade` upgrades now
   (the plan, then it asks; `-y`); `--tonight`, `--cancel` kept; `--now`, `--policy` and `--set`
   deleted, no aliases. The settings a noun of their own: `anfs updates show` (each value's
   layer) and `anfs updates set KEY=VALUE...` (`KEY=` the default again). The tick runs
   `-n --fetch`. Tests: core's upgrade.bats.
2. The settings (Q2, Q6 and the 2026-12-25 defaults): `check: daily`, `download: false`,
   `install: ask|tonight` (new: with `tonight` the tick schedules a new set for the window
   itself), `window: "03:00"` (two hours) or `HH:MM-HH:MM`, the host's to set, `notify: false`
   (was true), `development: true|false` (new, Q7, below). anfs/updates joins the system stack.
3. Telling the person (mammoth's ideas, Q5): `updates.notify` on sends, through `anfs notify`,
   a notice when a new set is ready (the version and `anfs upgrade`) and one when any upgrade
   ends (done, or rolled back, with the log's path); a failed or rolled-back upgrade notifies even
   with it off. The drain is the updater's (`anfs service down --all --save`: dispatch paused,
   sessions waited for, saved and stopped); a busy host that is still busy after the wait stops
   with nothing changed and says what was busy; Tonight is put off to the next night, counted in
   `scheduled`, the page saying why after three.
4. The bash fault (Q3): a bug item; service.sh writes `LANG` into every unit's environment, the
   test helpers set it, upgrade.sh's own `export LANG=C` goes.
5. The words (Q4): "host" in the prose and messages, `updates:` the host's update settings (never
   "policy"), AGENTS.md's "Machine care" becomes "Updates"; the guide and help reworded.
6. The development branch (Q7 b): `development: true` sets anfs/kernel's ref to its default
   branch (edge); `false` leaves it there until a release's tag is newer than what it runs, then
   the tick sets the ref to that tag (stable), and `anfs updates show` says "leaves main at the
   next release" meanwhile; a host off it runs releases only, its checkout at a tag.
7. The page (anfs-0ha10's core plugin; CLI first, the page only calls RPC): About (the version,
   stable or edge, the host) and Software Update (Status with Check now and the last run's rows;
   Automatic updates, Download ahead, Install automatically, Quiet hours, Notify me, Development
   branch), each row a form that works without JS and a Stimulus toggle; Install now, Tonight,
   Cancel run detached as Restart does (anfs-zpilh); the logo's dot and a banner when a set is
   ready, refreshed by the `upgrade.*` events. Its suite in the ui's dev image (the person's
   podman exception), a headless check at 1440x900 and 390x844.

Only a host proves: a real release seen and installed through the updater, the notice shown by
the OS, linger's units at boot (BP1, after linden).

## Questions

Numbered afresh, frontier first; the Decided entries below name the earlier lists' questions by
their text.

**Decided:** (the person, 2026-12-29) Q1 yes; Q2 yes, with the quiet window the user's to set (`anfs updates set window=HH:MM` and its length, a Settings row; 03:00 for two hours only the default); Q3 yes; Q4 yes; Q5 yes; Q6 yes. Q7 b: a host switched off the development branch stays where it is until the next release's tag is newer, then follows tags (the row: "Leaves main at the next release"); off, a host runs releases only, its checkout at a tag, never main's later commits.

1. The command's shape, by the grammar (anfs-gptfs, proposed; `check` is only a verdict on what is
   about to happen, anfs-g2buy, decided): `anfs upgrade -n` is what is ready, from the last check
   (`--fetch` looks first, as `anfs source list --fetch`), the read the ui calls, in rows of THING
   CHANGE STATUS DETAIL; `anfs upgrade` upgrades now (the plan, then it asks; `-y`), `--tonight`
   and `--cancel` kept; the settings a noun of their own, `anfs updates show` and `anfs updates
   set KEY=VALUE`, with `--policy` and `--set` deleted (no aliases)? Recommended: yes. A yes
   changes upgrade.sh's declarations and tests, the tick (it runs `-n --fetch`), the guide and
   AGENTS.md's section, and gives the ui its read. Reworded: was anfs-c1d9b's unconfirmed choice
   of one command with flags, `anfs upgrade` alone the check.
2. anfs-c1d9b's other choices, unconfirmed, stand as built: `check: daily`, `download: false`,
   `window: "03:00"` for two hours; the check runs `brew update` only when this user owns
   Homebrew, a download is `brew fetch` of anfs's formulas; the way back automatic for what can go
   back (sources, packages; an upgraded formula stays); the timer every 15 minutes; the events'
   subject the host's short name, no `drained` event; agm's drain waiting for runs `working` only,
   at most 30 minutes? Recommended: yes. A yes builds nothing; the log's "not confirmed" lines
   become this decision. Still open since 2026-12-24.
3. The bash fault (Homebrew's bash 5.3 on macOS segfaults now and then in a subshell unwinding a
   `local LC_ALL=C` when no locale is set: every launchd agent's and systemd unit's environment,
   every `env -i` test): a bug item in this document store, fixed in core, service.sh writing `LANG`
   into the units' environment and the test helpers setting it, and upgrade.sh's own `export
   LANG=C` deleted? Recommended: yes. A yes: one bug item and its fix in kernel (service.sh, the
   bats helpers, upgrade.sh); anfs-flywa's fail-closed version compare stays. Reworded: `anfs bug`
   is deleted (anfs-tu6kr), and no stopgaps, so the export goes with the fix.
4. The words, through the domain-modeling skill: "host" in this design's prose (the consumers'
   glossary: a computer running anfs), not "machine" (there: a virtual machine pmm runs);
   `updates:` is the host's update settings, not a "policy" (there: a value a space may tighten,
   never loosen); "machine care" goes (AGENTS.md's section becomes "Updates")? Recommended: yes. A
   yes rewords the guide, AGENTS.md, upgrade.sh's help and messages; machine.yml keeps its name.
   New: the glossaries' words checked since anfs-c1d9b.
5. A busy host and a failure: Install now on a host whose agents are at work waits for their runs
   (agm's hook, at most `AGM_DRAIN_TIMEOUT`), then stops with nothing changed and says what was
   busy, with no "Install anyway"; Tonight is put off to the next night, the ui saying why after
   three; and a failed or rolled-back upgrade notifies even with Notify me off? Recommended: yes. A
   yes: upgrade.sh notifies on those outcomes whatever `notify:` says, and counts deferrals in
   `scheduled`; agm's hook as built. Reworded: was "refuse and list what is busy": the drain is
   built and waits first.
6. Quiet hours: one window per host, `updates.window` (built: `03:00` local for two hours), a row
   on Settings with the first page; a window missed (the host asleep) moves to the next night,
   never at the wake (built)? Recommended: yes. A yes moves the row into step 5; nothing in the
   CLI. Merged: the 2026-12-20 list's quiet hour (03:00 for every host, or a row?) and
   anfs-c1d9b's missed window.
7. Development branch off: anfs/kernel's ref back to the newest tag at once (dropping main's
   commits past it; ppm installing the older packages again), or stay on main until the next
   release's tag is newer, then move? Recommended: stay until the next release: Homebrew has no
   downgrade and the packages' versions would go back. A yes: the toggle writes the ref when a
   newer tag exists, and until then the row says "Leaves main at the next release". Reworded: main
   carries the last release's version now (`vrm freeze`), not `0.51.0-dev.N`.

**Decided:** (the person, 2026-12-25) questions 1 to 3 (of the 2026-12-20 list) as recommended:
the check on by default on a fresh host; installing automatically off by default (it asks), and
when on it means tonight unattended, never now; the OS note a host switch on Settings, off by
default. This item and anfs-c1d9b (machine care: an upgrade policy in machine.yml, a timer, hooks
for the layers) are merged into one design.

**Decided:** (the person, 2026-12-23, in anfs-c1d9b) core owns the care of a host, with hooks for
the layers above; its settings live in machine.yml; a new host never installs on its own: like
macOS, it tells the person an update is ready and what it brings, downloads it ahead when the
settings allow, and installs only when the person says (now, or in the window tonight). The ui's
part: anfs-0ha10's core pages, calling `anfs upgrade` through RPC (CLI first).

**Decided:** (answered by the Decided of 2026-12-25 above) anfs-c1d9b's "anfs/updates in the
system stack, or opt-in?": in the system stack, since the check is on by default on a fresh host.

**Decided:** (answered by anfs-ne9ln, 2026-12-24) anfs-c1d9b's "pause this Mac's dispatch again,
and file the sweep that ran a bare `agm resume`?": the coordinator restored the pause with its
reason on 2026-12-24, and the sweep is anfs-ne9ln.

**Decided:** (answered by anfs-c1d9b's Decided, 2026-12-23) the 2026-12-20 list's "core's
packages only, not the brew and mise software they declare?": an upgrade is the host's care, so
every installed package and the software it brought (`ppm upgrade`); software no package brought
is never touched.

**Decided:** (answered by anfs-ewjz8's Decided, 2026-12-23) the 2026-12-20 list's "node2, bp1
and Sapphire follow the hub's version?": no; each host by its own settings, to the newest release;
no canary or staggering; a breaking release is upgraded together, organised by the fleet's
manager.

**Decided:** (answered by the person's rules: hosts move by commands the person runs; nothing in
production, 2026-12-24) the 2026-12-20 list's "the person's repos never migrated unattended,
reported with a link, run by you?": yes, with no "still read" window for the old shape: an upgrade
never runs `wsm migrate` or `dsm migrate`, it ends with them as `next:` lines the person runs.

## Log

### 2026-12-29

- This Mac, 2026-12-29, the person's go: stm install anfs/system installed anfs/updater and anfs/updates (io.anfs-updater and io.anfs.updates loaded, ~/anfs-updater removed); anfs updates show gives the defaults, development true (main); anfs upgrade -n plans 3 packages and 5 software with the updater step; the ui restarted, /admin/settings shows Software Update, after one check 8 updates are ready. Not run: an actual upgrade.
- state: draft → done (claude)
- The person, 2026-12-29: development unset follows what the core source tracks (a tag on a fresh install, main on a development host): yes. Merged to kernel main (60d2bfbc..58c51733).
- anfs updates show gains version and available (the release the last check found), so the banner and Settings name it without a Check now and Later is keyed on it (kernel dead80c9 before the rebase). Branch updater-prod rebased onto main (10 commits: linden's, then lizard's CLI and page); after it: 104 bats tests pass but the known system.bats setup fail (also on main), the settings plugin's 20 and updates_test's 9 in the dev image, ownership, layering, calls, tool validate ok. Not merged: it changes the live installs.
- Step 7 built in the job updater-prod (kernel e0b9e796, e121af33; not merged): core's Settings, packages/core/ui at /admin/settings (About; Software Update: Status with Check now and what the check found, Install now detached via anfs.call.create and followed until the ui answers, Tonight, Cancel; Automatic updates, Download ahead, Install automatically, Quiet hours, Notify me, Development branch), only anfs updates show/set and anfs upgrade through the toolkit API; the ui's banner on every page and the logo's dot while a set is ready (Later per browser), redrawn on upgrade.* events. Tests: plugin 20 runs green, the ui's updates_test 8 green, the ui suite's 4 fails also on the branch without it, RuboCop at its baseline; headless check 47 ok at 1440x900 and 390x844, light and dark, against a trial ui on 9487 with a fake toolkit API. Gaps: anfs updates show has no available version (the banner says the count, Later is keyed on it); a form posted without script gets 403 in Chromium (Origin null under the ui-kit's Referrer-Policy no-referrer, plugin_act's same-origin check: a ui-kit fix); the vendored SDK has no anfs.updates methods (called by name).
- The CLI half built in the job updater-prod (kernel branch updater-prod, after linden; not merged): anfs upgrade -n is what is ready as rows of THING CHANGE STATUS DETAIL (--fetch checks first; --json those rows and a result: version, available, ready, checked, scheduled, put_off, last, notes), bare anfs upgrade the plan, the question (-y) and the run, --tonight and --cancel kept, --now, --policy and --set deleted; the settings are anfs updates show (each value's layer) and anfs updates set KEY=VALUE (KEY= the default); the tick runs the -n --fetch check. New keys install: ask|tonight (the tick schedules a new set once per set) and development (Q7 b: true sets the core source's ref to main; false holds it until a release's tag is newer, then the tick sets the ref and the upgrade checks it out; unset, what the core source follows; Homebrew's anfs: skipped); notify defaults to false; anfs/updates is in the system stack. A busy host (a before hook, or the updater's drain) stops with nothing changed, naming what was busy; at the window it is put off a night, counted. Notices: with notify on a new set, an upgrade done, a put-off; a failure or roll-back always, with its log. The bash fault is anfs-8ypbp (LANG in every unit). The words: host, the host's update settings; AGENTS.md's section is Updates. Next: the ui page (step 7).

### 2026-12-25

- Merged with anfs-c1d9b (claude-code, the person's decision): retitled; the design rewritten on
  what anfs-c1d9b built (`anfs upgrade`, machine.yml's `updates:`, anfs/updates, the callbacks),
  `anfs update` and `ANFS_UPDATE_*` dropped; Blocked by cleared (0.50.0 and 0.51.0 shipped, so
  `after: [anfs-dcp1f]` is gone); every open question checked against the decisions since
  2026-12-20: five answered (moved to Decided), the rest reworded and ordered.
