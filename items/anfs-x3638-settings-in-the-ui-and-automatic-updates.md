---
type: item
id: anfs-x3638
title: "Settings in the ui, and automatic updates of anfs core: a check, a note, Install now or tonight"
kind: plan
state: draft
unit: ui
created: 2026-12-20
generated: {by: claude-code, at: "2026-12-20T10:25:48+08:00"}
needs: person
after: [anfs-dcp1f]
refs: [anfs-lje1i, anfs-zpilh, anfs-dd5r, anfs-hgiui]
---

# Settings in the ui, and automatic updates of anfs core: a check, a note, Install now or tonight

The person (2026-12-20): an About/Settings control in the ui, Settings like Apple's (rows with
on/off toggles). To start: the version running; **automatic updates** on/off; **run the
development branch** yes/no (edge = main, stable = the latest release tag, through sources'
`ref:`). Automatic updates means **anfs core and its dependencies**: the lockstep release
(anfs-lje1i: core, runtime/anfsd, events), not just the ui. As phone apps do: a background check
every so often, a note when an update exists, and Install: now or tonight, as macOS does.

What anfs has today, the gaps, and what macOS, Homebrew, unattended-upgrades, Tailscale and Docker
Desktop do: the research attachment,
[anfs-x3638-settings-in-the-ui-and-automatic-updates.research.md](anfs-x3638-settings-in-the-ui-and-automatic-updates.research.md).

**Blocked by:** the 0.50.0 release (anfs-dcp1f, in progress): sources' `ref:` and `anfs src
set-ref`, the first `v*` tag, `release.yml`, semver ordering (`lib/anfs/version.sh`), the About
popover.

## Recommended default

**Check on, install asks, notifications off.** A fresh host checks daily in the background and
shows the update in the ui (a badge and a banner); nothing is installed until the person taps
Install now or Tonight. "Install automatically" (tonight, no prompt) is a per-host opt-in. The OS
notification is off until the person turns it on (anfs-hgiui decision 8). This is macOS's split
(check and download on; installing what restarts asks) and Tailscale's (auto-install opt-in per
device). A failed install always rolls back and always shows in the ui.

## The design

### 1. Settings: where they live, the page

- **One truth per setting, the files that exist.** Host settings are `ANFS_UPDATE_*` lines in
  core/anfs's `anfs.env` (shipped, commented defaults, held by `settings.bats`); the host's values
  in `anfs.local.env`, written by `anfs config set` only. The ui reads `anfs config list --json`
  (a read) and writes `anfs config set NAME=value` (a write, the ui's `toolkit: write` grant)
  through `anfs rpc`. No settings store in the ui.
- **The branch is not a setting**: it is core's `ref:` in the sources list. The toggle runs `anfs
  src set-ref --unset core` (edge) or `anfs src set-ref core v<latest>` (stable); the page reads
  `anfs src show core --json`'s `ref`. A `v*` tag is stable; no ref or a branch is edge.
- **The page** `/settings` in core's ui (not a plugin: the toolkit's own): grouped rows, phone
  first, as iOS Settings. A Phlex view `Views::Settings` with a small shared part,
  `Views::SettingsGroup` (a titled card of rows: label, detail, a control or a chevron) on
  `RubyUI::Switch` (already loaded). Each toggle is a form (POST `/settings/<name>`, same origin,
  CSRF, a viewer who may act, as Restart is): it works without JS; a Stimulus controller posts
  it at once and shows the row's error (rpc's `error`, or 77's "run this in a terminal").
  Reached from the About popover ("Settings…"), the System menu and, on a phone, the System tab.

```
About
  anfs                         0.50.0 · stable  ›   (opens the About popover's detail)
  Host                                    node2
Software Update
  Status          Up to date · checked 2 h ago  ›   (Check now; the last run's log)
  Automatic updates                       [ on ]    ANFS_UPDATE_CHECK
  Install automatically (tonight)         [off ]    ANFS_UPDATE_INSTALL=ask|tonight
  Notify me                               [off ]    ANFS_UPDATE_NOTIFY
  Development branch (main)               [off ]    core's ref:
```

  When an update waits, Status reads "0.51.0 is available" with **Install now** and **Tonight**
  under it, and the logo carries a dot (the About popover says the same, with a link here).
  The first settings and their effect:
  - **Automatic updates** (`ANFS_UPDATE_CHECK=on`): the check's timer is loaded (off: unloaded;
    the unit stays written, as `brew autoupdate stop`). Check now works either way.
  - **Install automatically** (`ANFS_UPDATE_INSTALL=ask`): `tonight` installs at the quiet hour
    without asking; never "now" unattended.
  - **Notify me** (`ANFS_UPDATE_NOTIFY=off`): on, the check calls `anfs notify` once per new
    version (and on every failed install).
  - **Development branch**: set-ref as above; edge to stable asks first (Q4).
  - Later, the same pattern for what is already in anfs.env: `ANFS_NOTIFY` (this host's OS
    notifications), `ANFS_EVENTS`, `ANFS_HOST` (read-only once on a bus), the quiet hour.

### 2. The update check

- **`anfs update check`** in core/anfs (`lib/anfs/update.sh`), `anfs update status [--json]` (a
  read: the ui polls it). State in `$ANFS_STATE_HOME/update/status.json` (channel, installed,
  latest, commits behind, checked, last error, consecutive failures).
- **What it compares.** Stable: the highest `v*` tag on core's origin without a pre-release
  (`git ls-remote --tags`, ordered by `anfs_version_newer`) against the tag core is at. Edge:
  `git fetch` core, then origin/main's `release.yml` version and commit count against HEAD's,
  plus `ppm list --status=outdated` for core's packages (on edge the checkout already moves on use,
  `ANFS_UPDATE_CACHE_DURATION`; the hooks, restarts and migrations do not: the research has it).
  One source is enough: a core tag pins anfsd (`pins.yml`) and the events spec. The remote is the
  source's own url (a host whose sources come through a mirror checks the mirror).
- **How often.** Stable daily, edge every 6 hours, each with a randomized delay of up to an hour,
  and once at load; a missed run catches up (launchd runs a missed interval at wake; systemd
  `Persistent=true`). `ANFS_UPDATE_CHECK_EVERY` to change it.
- **The timer.** `lib/anfs/service.sh` grows a timer kind: `[every]` / `[at]` and a one-shot
  program, written as launchd `StartInterval` or `StartCalendarInterval` and as a systemd
  `.service` (Type=oneshot) plus `.timer` (`OnUnitActiveSec=` or `OnCalendar=`,
  `RandomizedDelaySec=`, `Persistent=true`). core/anfs's post_install writes `io.anfs.update-check`
  / `anfs-update-check.timer`; `post_remove` and implode remove it.
- **Offline and failure.** A failed check changes nothing but `status.json` (last error, failure
  count) and the run log; it is retried at the next interval. Only after 3 failures in a row, or 7
  days without a good check, does it publish `update.check.failed` (warn) and the ui say "Could
  not check since …". Never a notification for a failed check.
- **The event.** A new version (first seen, once) publishes `anfs_publish --host update.available`
  (`io.anfs.update.available`; data: channel, installed, available, commits) in the host scope:
  the bus carries it to the hub. Then `update.installed`, `update.failed`, `update.rolled-back`
  from the install. The types go into the events spec with the next release.
- **The ui** reads `anfs update status` (the bus's event refreshes it live): the logo's dot, a
  banner on every page like the stale one ("anfs 0.51.0 is available · Install now · Tonight ·
  Later"; Later hides it until the next version), and the Settings rows.
- **How this note relates to anfs notify.** The banner and badge are the ui's and always on with
  the check. The OS notification is `anfs notify`, off by default as decision 8 says. anfsd's
  delivery is a space's `rules:` (`- {on: <type>, notify: person}`), but this event is the host's,
  not a space's: no space's rules can turn it on. So the switch is the host's, `ANFS_UPDATE_NOTIFY`
  on the Settings page, and the check calls `anfs notify` itself (Q3).

### 3. Install now or tonight

**`anfs update install [--tonight|--cancel]`**, run by the ui as a detach (anfs-zpilh:
`{"detach":[["anfs","update","install"]],"name":"anfs-update","yes":true}`), since it restarts
the ui that asked. The page shows the steps as they pass (the detach's log) and reloads when the
new ui answers, as Restart does.

1. **Preflight; stop if busy.** Not interrupted: a held lease in state `working` (an agent at
   work, any harness: lease.sh names none), anfsd's dispatched runs in flight, another detach or
   ppm/src lock, a source with local changes or unpushed commits on core (the anfs-ox8c guard).
   An open terminal or a session without a lease is invisible to core: a package may declare a
   busy probe (`meta: {busy: <command>}`, exit 0 = busy), the contract a harness's stack package
   fills (core names none). Now: refuse, list what is busy. Tonight: put off to the next night;
   after 3 nights, the ui says why.
2. **The rollback point**: core's ref and HEAD, the installed versions (`ppm list --json`), the
   ui's image, into `$ANFS_STATE_HOME/update/rollback.json`.
3. **Drain anfsd**: start nothing new, let what runs finish (a new anfsd verb; until it exists,
   step 1's refusal covers it).
4. **The code**: stable `anfs src set-ref core v<new>` then `anfs src update core`; edge `anfs src
   update core`.
5. **The packages**: `ppm upgrade` of core's installed packages whose version changed, hooks
   included (anfsd's pinned binary, sha256-checked), not the third-party software they declare
   (Q6).
6. **Migrations**: core's own state, yes. The person's repos (`wsm migrate`, `dsm migrate`) are
   never rewritten unattended: the update reports which need it, with a link, and the old shape
   stays read for a release (anfs-lje1i's "still read" window), so a rollback needs no reverse
   migration (Q5).
7. **Restart**: `anfs bus restart` (nats, then anfsd); the ui last, `pcm down ui` / `pcm up ui`
   (a build first when its image changed).
8. **Health**: every core tool's `--version` is the release's; `anfs bus status` ok; anfsd answers;
   `anfs rpc` `{"version":true}`; the ui answers 200. Pass: `update.installed`.
9. **Rollback on failure** at 4 to 8: set-ref back, `src update`, `ppm install -r` of what changed
   (ppm cannot downgrade with upgrade), restart, health again; `update.rolled-back` (error), the
   ui's banner with the failed step and its log, and `anfs notify` whatever Notify me says
   (Q9). Edge's rollback needs set-ref to take a commit.

**Tonight** is a one-shot at the quiet hour (`ANFS_UPDATE_HOUR=03:00`, local; a fixed hour, never
a randomized one), written through the same timer kind (launchd `StartCalendarInterval` once,
removed after it ran; systemd `OnCalendar=` with `Persistent=true`). A Mac asleep at 3 runs it at
wake: it checks the hour again and waits for the next night if the person is likely there (a
lease or a terminal) — preflight decides, not the clock. `--cancel` removes it; the ui shows
"Installs tonight at 03:00 · Cancel".

**Fully automatic vs notify-then-ask.** Recommended default: ask (above). Fully automatic means
"tonight, unattended, after preflight", opt-in per host; never an unattended "now", never across
a busy host, never a migration of the person's repos.

### 4. Several hosts

- **Each host's setting is its own** (its anfs.local.env), as Tailscale's: the hub never flips
  another host's switches.
- **The hub sees, and may ask.** Each host's `update.*` events reach the hub on the bus; the hub's
  ui shows every host's version, channel and state (anfs-dd5r's report back; the hosts view). An
  "Update all" on the hub is a request per host (pull, not push: anfs-dd5r), which each host runs
  under its own preflight; one host at a time, the hub last.
- **Follow the hub** (`ANFS_UPDATE_TARGET=hub`): a host's "latest" is the hub's installed release
  rather than the newest tag, so node2, bp1 and Sapphire move only after the hub did: the dev Mac
  edge, the hub stable as the canary, the rest behind it (anfs-lje1i's rollout). Recommended for
  the other hosts (Q7).
- **Getting there**: the other hosts are on 0.49 and update by hand over SSH; one last round by
  hand (to 0.51.0, which carries `anfs update`), then they keep themselves.

### 5. Layering

All core: `anfs update` and its state (core/anfs), the timer (service.sh), the settings
(anfs.env), the page and banner (core/ui), the drain (anfsd: runtime, core's dependency), the
event types (events). No stack tool, no harness. What core cannot see (a terminal, a
harness's session) comes in through a declared contract (`meta: {busy:}`), filled by stack, as
the ui's plugins are (core AGENTS.md "Layering").

## Steps, smallest first

First usable version (stable only; check and ask; Install now):

1. `anfs update check|status [--json]`, `status.json`, `update.available` (host scope);
   `ANFS_UPDATE_*` lines in anfs.env; bats with a fake remote of tags.
2. service.sh's timer kind (both platforms, stubbed launchctl/systemctl in bats); core/anfs installs
   `io.anfs.update-check` when `ANFS_UPDATE_CHECK=on`.
3. `anfs update install` (now): preflight (leases, anfsd runs, locks, the ox8c guard), the
   rollback point, set-ref and src update, `ppm upgrade` of core's changed packages, bus restart,
   ui restart, health, rollback; migrations reported only. Proven on a test VM from 0.50.0 to a
   test tag and back.
4. The ui: the logo's dot, the banner, `/settings` with About, Status, Automatic updates and
   Install now, through rpc (detach); specs and the headless Chrome check at 1440x900 and 390x844.

Later:

5. Tonight: the one-shot, `--cancel`, deferral when busy.
6. Install automatically (tonight, unattended), opt-in.
7. Notify me (`anfs notify`).
8. The Development branch toggle; edge's check (commits behind, outdated packages); set-ref to a
   commit for edge's rollback.
9. anfsd's drain; the `meta: {busy:}` contract and its first adapter in stack.
10. Hosts: versions on the hub, Update all, follow the hub.
11. More rows: `ANFS_NOTIFY`, `ANFS_EVENTS`, `ANFS_HOST`, the quiet hour.

## Questions

**Needs the person:**

1. Default for Automatic updates (the check) on a fresh host: on (recommended, as macOS) or off?
2. Install automatically off by default (ask), and when on it means tonight unattended, never now:
   agreed?
3. The OS note as a host switch on Settings (`ANFS_UPDATE_NOTIFY`, off), since an update is the
   host's and no space's `rules:` can reach it: agreed, or a host-level `rules:` instead?
4. Development branch off (edge to stable): go back to the latest tag at once (a downgrade from
   `0.51.0-dev.N`), or stay until the next release lands?
5. The person's repos never migrated unattended (`wsm migrate`, `dsm migrate`): reported with a
   link, run by you?
6. An update upgrades core's packages only, not the brew and mise software they declare (a ppm
   option to add)?
7. node2, bp1 and Sapphire follow the hub's version (recommended) or each the newest tag?
8. The quiet hour: 03:00 local for every host, or a row on Settings from the start?
9. Install now on a busy host: refuse and list what is busy (recommended), or offer "Install
   anyway"? And a failed install notifies even with Notify me off?

**Decided:** (the person, 2026-12-25) questions 1 to 3 as recommended: the check on by default on a fresh host; installing automatically off by default (it asks), and when on it means tonight unattended, never now; the OS note a host switch on Settings, off by default. This item and anfs-c1d9b (machine care: an upgrade policy in machine.yml, a timer, hooks for the layers) are merged into one design.
