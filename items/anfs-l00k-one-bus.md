---
type: item
id: anfs-l00k
title: "One bus across two Macs"
kind: plan
state: done
unit: remote-agents
alias: [remote-agents/03]
created: 2026-12-15
objective: "Two Macs, one bus: an event on either host (first: a filed report) reaches the other within seconds, and the person is notified; the thin first slice of M8, before the rest of chorus"
v1_status: "built 2026-12-15 (approved by the person 2026-12-15); the two-server test passed on this Mac; the live test on the two Macs waits for the person (Needs the person, below) and for runtime v0.5.0's release"
---

# 03 — One bus across two Macs

## Why (the person, 2026-12-15)

An agent on the other Mac (the LGAT Solana spike) filed a bug report with `anfs report`. It went to
a file on that Mac (`ANFS_REPORT_TO` is not github there, and the agent has no GitHub access), so
nobody saw it. "The multi host chorus plan is going to come in very handy very soon." This plan
moves the smallest useful part of M8 ahead of the rest of chorus (ROADMAP step 7).

**Done when:** an agent on Mac B runs `anfs report ...`; within seconds Mac A shows an OS
notification naming the report, its host and how to read it, and `anfs events ls` on Mac A lists
the event with Mac B as its host. Either Mac can be the one that files. The link survives one
host sleeping or rebooting (it catches up from JetStream), and works with only the tailnet.

## What exists

- Every tool writes events to the per-space log files; `anfs report` writes `report.filed`
  (agents/01). anfsd ships the files to the host's NATS JetStream (stream `ANFS`), once per event id.
- The `chorus` stack (decision 20) installs core/nats, core/anfsd, core/ui and stack/chorus on a
  host. The other Mac runs the bus; this Mac does not yet.
- The design: `notes/multi-machine.md` (layer 3, messages: NATS leaf nodes over the tailnet;
  JetStream KV for claims and leases later). Tailscale worked by hand (the tailnet demo).

## Scope

1. **Leaf nodes in core/nats** (nats.env): a host is a hub (`ANFS_NATS_HUB=true`: a leafnode
   listener on its tailnet address only, never 0.0.0.0) or joins one (`ANFS_NATS_LEAF_URL=
   nats-leaf://<hub's tailnet name>:7422`). The leaf's credentials: one NATS user per joining host,
   its password in 1Password through vsm/fnox (never in a file in a repo); `anfs bus` shows the
   link (up, hub, last seen).
2. **One stream, many hosts**: each host keeps its own `ANFS` stream (it works offline); the hub
   gathers the others' with JetStream sourcing (`ANFS` on the hub sources each leaf's stream over
   the leaf connection's JetStream domain), so the hub holds every host's events and a leaf can
   read the hub's. Decide in the build: sourcing into the hub only (star), or each host sourcing
   every other (mesh of two). Event ids are unique, so nothing is doubled.
3. **The host on every event**: an extension attribute (`anfshost`: the host's short name, from
   `ANFS_HOST` else `hostname -s`), set by the emitter; anfs-io/events gains it (spec 1.3.0, a
   conformance example); `anfs events ls` shows a HOST column when events from more than one host
   are present.
4. **The first reaction: notify** (chorus's notifications, decisions 15/18, starting here): a
   durable consumer `chorus-notify` on the person's host turns `report.filed` (and, cheaply,
   `report.closed`, `site.failed`) from any host into an OS notification (`osascript` on macOS,
   `notify-send` on Linux), with the next command. It ships in stack/chorus (the agent layer),
   needs the bus, so it comes with the chorus stack; which hosts notify is a setting.
5. **Reading a report filed elsewhere**: `anfs report show <id>` on Mac A finds a file report filed on
   Mac B through the event's payload (the report's body is in the event, or the event says where
   it is and `anfs report show --host`), so nothing needs ssh. Decide in the build; the person's
   question is only "can I read it from here".

Not in this plan: the harness layer, dispatch and the inbox across hosts (chorus/03-05), claims
and leases (KV), herdr, tsm (Tailscale stays by hand), Linux hosts (works the same; tested later in
the VM phase).

## Prerequisites

1. The push; the other Mac repaired (`ppm install -r` of the outdated packages, `anfs install chorus`).
2. `anfs install chorus` on this Mac.
3. Both Macs on the tailnet with stable names (by hand, as in the demo).
4. **Needs the person:** which Mac is the hub (the one that's on most); the leaf passwords created
   in 1Password (vsm makes the item; the person approves).

## Tests

- bats: nats.env rendering for hub and leaf, the host extension, the notify consumer with a
  stubbed notifier, `events ls`' HOST column.
- Two NATS servers on one machine (hub and leaf on loopback ports, temp HOMEs): an event published
  on the leaf appears in the hub's stream and is notified; the leaf offline, then back: it catches
  up. No tailnet needed for this.
- Live, with the person: the two Macs over the tailnet; the done-when above.

## Open (for the person)

1. Hub: this Mac or the other one? Recommended: whichever stays on; a third always-on host later.
2. Notify on which events, beyond `report.filed`? Recommended: `report.*`, `site.failed`, and later
   chorus's approvals.

## Status (2026-12-15)

Built on branch `one-bus`, merged fast-forward into local main, not pushed (anfs-l00k-one-bus.log.md):

| Repo | Commits | Versions |
| --- | --- | --- |
| anfs-io/events | 4a59ee0 | spec 1.3.0 (`host`; report.filed `summary`, `summary_cut`) |
| runtime | b70d6b7, 6d2b098 | anfsd, next tag v0.5.0 (not tagged: the person's) |
| core | 4f2d732 | anfs 0.31.0, nats 0.3.0, anfsd 0.6.0 |
| stack | b233a22 | chorus 0.7.0, stack chorus 0.2.0 |

anfs-dev needed no change.

## Decisions (2026-12-15, the build)

1. **A star.** The hub's `ANFS` sources each leaf's through its JetStream domain, and nothing
   sources the hub's. A leaf's anfsd records the hub's `ANFS` into its own log through a durable
   consumer on the hub. No stream sources one that sources it back, so nothing loops and nothing is
   left to the dedup window. Two-way sourcing would echo each event back to its origin, and
   after a sleep longer than the 24 h window the echo is stored twice.
2. **The extension is `host`**, not `anfshost`: the spec's extension names carry no prefix (§10).
3. **The report travels in the event.** report.filed carries `summary`, at most 2048 bytes of the
   report without its diagnostics, with `summary_cut` when cut. `anfs report show <id> --host H`
   reads it from the local log. Nothing is fetched over the bus, and the filing host may be
   asleep.
4. **Only this host's events act.** Dispatch and the report sink skip other hosts' events; the
   recorder records them all.
5. **A NATS user per leaf host, with password only.** The password is the secret
   `ANFS_NATS_LEAF_<HOST>`, the same on both ends. nats-server takes no `permissions` on a leafnode
   user. The leaf's remote denies `anfs.>` both ways.
6. **chorus-notify** is a pull consumer per host, `chorus-notify-<host>`. On a leaf it reads the
   hub's stream, so it reports every host's events wherever it runs. Its events, hosts and
   notifier are settings (answers Open 2: `report.filed report.closed site.failed` by default).

## Needs the person

**Needs the person:** the live test on the two Macs over the tailnet.

1. **Choose the hub.** Pick the Mac that stays on; below it is **A**, and the other Mac is **B**.
   On each Mac, choose its bus name, `ANFS_HOST`: short, `a-z0-9-`, for example `mini` and
   `mbp2`. Set it on each Mac with `anfs config set ANFS_HOST=<name>`, or in
   `~/.config/anfs/anfs.local.env`.
2. **Release anfsd v0.5.0.** Push runtime's main, tag `v0.5.0` and publish its release (the
   release workflow, `release.yml`, builds the four binaries). Then, in core, run
   `packages/anfsd/tests/pins --print` and put the new version and sums into
   `packages/anfsd/pins.yml`; this bumps core/anfsd. Until then, set
   `ANFSD_BIN=<a go build of runtime main>` on both Macs: v0.4.0 has no host, sourcing or guard.
   Also bring the other Mac's unpushed runtime commits (agents/04a, 06b, 06c) in before the tag
   (BACKLOG).
3. **Make B's password in 1Password**, once, on either Mac:
   1. Run `vsm secret add ANFS_NATS_LEAF_<B> --vault <your ops vault>`. Paste a value from
      `openssl rand -hex 32` at the hidden prompt.
   2. Commit and push your source's fnox `secrets.toml`, then pull it on the other Mac
      (`ppm install <source>/fnox` there if vsm says so).
   3. Check it on both Macs with `fnox get ANFS_NATS_LEAF_<B> >/dev/null && echo ok`. It must not
      print the value.

   vsm warns that no package declares the name for a command. That is expected: core/nats reads it
   with `fnox get`.
4. **Install the chorus stack on this Mac.** Push core and stack first, then run
   `anfs install chorus`. The other Mac has it already; update it with `ppm install -r` for
   core/anfs, core/nats, core/anfsd and stack/chorus.
5. **Settings on A** (the hub), in `~/.config/nats/nats.local.env`:

       ANFS_NATS_HUB=true
       ANFS_NATS_LEAF_LISTEN=<A's tailnet IPv4: tailscale ip -4>
       ANFS_NATS_LEAVES=<B>

6. **Settings on B** (the leaf), in `~/.config/nats/nats.local.env`:

       ANFS_NATS_LEAF_URL=nats-leaf://<A's tailnet name>:7422
       ANFS_NATS_HUB_NAME=<A's ANFS_HOST>   # only when the tailnet name's first part is not it

7. **Restart and check.** On A, then on B: `anfs bus restart`, which renders server.conf and
   link.env and restarts nats and then anfsd. Then run `anfs bus status`. On A, the row
   `link <B>` should be `ok up`; on B, `link ok up: a leaf of <A>`. Run `chorus notify status` on
   each: the service is running and the bus is hub, or "leaf of <A>".
8. **Verify the done-when.**
   1. On B, in a space, run
      `anfs report --title "one bus test" --actual "testing" --expected "a notification"`.
      Within seconds A shows "chorus: a report filed on <B>", naming
      `anfs report show <id> --host <B>`. B notifies too, through the hub's stream; set
      `CHORUS_NOTIFY_HOSTS` on B to leave its own events out.
   2. On A, `anfs events ls` lists it with a HOST column of `<B>`, and
      `anfs report show <id> --host <B>` prints its summary.
   3. Swap the roles of filer and reader: file on A. B notifies, and B's `anfs events ls` shows
      it, recorded from the hub.
   4. Take B off the bus: on B, run `anfs bus stop nats`, or take it off the tailnet.
      1. While it is off, A's `anfs bus status` shows `link <B> down`, with when it was last seen.
      2. File a report on B, then bring B back: `anfs bus start`.
      3. The report reaches A and is notified once.
      4. Do the same with B asleep or rebooted, filing on A while it sleeps. B records A's report
         when it wakes.
