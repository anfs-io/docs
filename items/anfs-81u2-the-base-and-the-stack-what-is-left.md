---
type: item
id: anfs-81u2
title: "The base and the `chorus` stack: what is left"
kind: task
state: draft
unit: agents
tags: [toolkit]
created: 2026-12-15
---

# The base and the `chorus` stack: what is left

**The base and the `chorus` stack: what is left** (chorus decision 20, built 2026-12-15:
cce5b7b, af71f22; `../units/chorus.md`):
- **Onboarding may ask whether to scale up** (later, with setup/06's VM work): "more than one
  machine, or agents working for you?" → `anfs install chorus`. Not before the onboarding revisit.
- **Dispatch, the inbox and approvals still ship in core/anfsd** (`anfs-agents`, `anfs-inbox`),
  so they come with the chorus stack but are not stack/chorus's yet. Moving them is chorus plan
  05 (decision 16): `anfs-agents` and `anfs-inbox` to stack/chorus; anfsd's dispatcher, inbox
  and notifier off unless chorus is installed; `dispatch:`, `land:`, `approvals:`, `notify:`
  read by chorus, not wsm; `anfs interaction` and its skill; wsm's harness settings. Not a
  move to make by hand: anfsd (runtime) and their tests change with it.
- **anfsd's first start on a machine with history**: the shipper ships every month file from
  its start (verified, runtime `internal/spool`: no cursor is offset 0), but the dispatcher's,
  the report sink's and the notifier's consumers are made (deliver new) concurrently with it, so
  old events may reach them as new: each matching dispatch rule rejects them as `stale` (a
  `run.rejected` each), the notifier may count old `approval.requested`. Verify on a machine
  with a long log; if so, make those consumers start after the shipper's first catch-up (or
  from anfsd's first start time). runtime's.
- **A package or skill a stack's manifest drops keeps the stack's claim** (`by: stack:<id>`)
  until `anfs remove`: stacks.sh lets go only of containers and machines a manifest no longer
  declares (`_stack_let_go_dropped`, core/system's core/ui). For packages it would mean `ppm
  remove --by` at install time; decide whether an install may remove.
- Checked, no action: the dashboard started on the base with no reader file (done) Superseded
  (core 45d2316, below): the ui no longer starts without the bus.
- Done: **core/ui depends on the bus** (core 45d2316: pcm 0.14.0, ui 0.5.0, core/system 0.2.1;
  the person 2026-12-15): `container.yml` `depends:` is new in pcm (packages, as package.yml's
  `depends:`; the dependency rule; `lib/pcm/packages.sh`). `pcm up`/`install`/`run` have ppm
  install them first with the claim `container:<id>` (before validate, so core/nats's reader
  file is there to mount); `pcm remove` and `pcm implode` let go. core/ui `depends: [nats,
  anfsd]`; its reader mount is a plain required volume again, and pcm 0.13's optional
  `x-pcm.mounts` `source:` is removed (only the ui used it). The ui's states: "Bus broken"
  (password missing or unreadable: `ppm install -r core/nats`) and unreachable ("is it running?
  anfs bus status"); neither names chorus. Checked in a throwaway Debian container (base from
  `install.sh --sources`, then `pcm up ui` alone): core/nats and core/anfsd installed, claimed
  `container:core/ui`, the reader file made, the ui started, `pcm show ui` lists them; a second
  up runs no ppm install; `pcm remove -y ui` removed both. Left:
  - **`ppm install` / `anfs install` of the ui alone** do not exist as routes: ppm installs
    packages and anfs stacks, so a container is installed by `pcm up|install` or a stack's
    `containers:` (both covered). A one-container stack is the way to `anfs install` it.
  - **The ui's container was gone by `pcm remove`** in the box ("containers none" right after
    `pcm up ui` said started): likely it exited at once in the nested box (the Linux NATS reach
    below, or rootless podman in the box). Not looked into; check with `pcm logs ui` on a real
    Debian host.
  - **`pcm show`'s `packages` is as written**, not resolved or with each one's state; and `pcm
    list --json` has no `depends`. Add both if the ui wants to show them.
  - **`anfs events validate`** still says "69 naming anfs install chorus" (done): it stays in the
    base, and names core/anfsd now (below; core b82721e).
- **The dashboard cannot reach NATS on Linux** (the box, 2026-12-15: Debian 13, podman 5.4,
  pasta): `ANFS_UI_BUS_URL` is `nats://host.containers.internal:47222`, which resolves to
  169.254.1.2 (pasta's map to the host), and NATS listens on 127.0.0.1 only: "Connection
  refused", the ui says "Bus unreachable". On macOS the podman machine forwards to the Mac's
  loopback, so it works there. Seen in a nested box (the outer podman's /etc/hosts entry removed
  to get the inner podman's own); confirm on a real Debian host or VM. Fixes: NATS also on the
  address pasta maps (`listen` on the host's address is wider than loopback), pasta's
  `--map-host-loopback` for the ui's network, or the ui on the host network.
- **`anfs bus status` says `notify fail` on Linux** ("anfsd has written no notify.json (an anfsd
  before agents/06c)") with the pinned release v0.4.0 (core/anfsd's pins.yml): the release may
  predate 06c, or the notifier writes nothing without a desktop session (the box had none).
  Check which, and pin a newer anfsd if it is the release.
- **`anfs events validate` stays in the base** as an optional path: it needs only anfsd's
  binary as the validator, not the bus. Move it to anfsd's package (`anfs-events`?) only if a
  second validator command appears. Done (core b82721e, anfs 0.30.0, anfsd 0.5.1; decided
  in ../units/chorus.md decision 20's notes): it no longer names `anfs install chorus` (core's
  code names no stack of another source) but `next: ppm install core/anfsd`; core/anfsd's `anfs
  bus|agents|inbox` say `ppm install -r core/nats`; system.bats holds core's code to it.
- **`anfs report wait` needs no bus path** (the person asked for "the bus when running, else
  polling"): it follows the log files, which on a host are never behind the bus, and the
  recorder writes what others publish into the same files (`.bus.jsonl`). A bus path would add a
  NATS client to bash for nothing; revisit with several machines (M8) only if a remote's events
  stop reaching the files.
- **Pre-existing**: core/anfsd's `inbox.bats` test 48 ("the toolkit API: ... refused under
  --grant read") fails on main 73fe8e0 too (`$STUB/anfsd.calls` differs). Not this change's.
