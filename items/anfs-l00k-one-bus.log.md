---
plan: remote-agents/03-one-bus
job: one-bus
date: 2026-12-15
---

# Log: items/anfs-l00k-one-bus.md

Built 2026-12-15 on branch `one-bus` in each repo (worktrees `~/work/one-bus/<repo>`), merged
fast-forward into local main, not pushed. Commits and versions are in the plan's status.

## What was built

- **The host extension** (anfs-io/events 1.3.0): `host`, not `anfshost`. The spec's §10 says
  extension names carry no prefix. The value is the host's short name, lower case, `a-z0-9-`, at
  most 63 characters (rule `host.form`). It comes after `spacepath` in the canonical order. A
  missing `host` means the reading host's own: events written before 1.3.0 have none.
  - New examples: `valid/report-filed-host.jsonl` and `invalid/host-bad.jsonl`.
  - The registry: report.filed's data gains `summary` and `summary_cut`.
  - `tools/check` passes (75 examples, the schema included).
- **core/anfs 0.31.0.**
  - `anfs_events_host` resolves the host. It takes `ANFS_HOST` from the environment, else from
    anfs.env (read with `anfs_conf_value`, so it also works where anfs's settings are not
    loaded), else `$HOSTNAME` before its first dot. The emitter writes it on every event.
  - `anfs events ls` adds a HOST column when the listed events come from more than one host.
  - `anfs report` puts `summary` into report.filed: the report's text without its diagnostics, at
    most 2048 bytes as escaped JSON (less when the title is long), cut on a UTF-8 boundary, with
    `summary_cut=true` when cut.
  - `anfs report show <id> [--host H]` reads another host's report from its event, with its status
    from the last closed or reopened event. An id filed on two hosts needs `--host`.
  - The events-spec fixture is updated to 1.3.0.
- **core/nats 0.3.0** (bus.sh, nats.env):
  - **Hub settings:** `ANFS_NATS_HUB`, `ANFS_NATS_LEAF_LISTEN` and `ANFS_NATS_LEAF_PORT` (7422).
    The listen address is required on a hub. `0.0.0.0`, `::`, `*` and an empty value are refused,
    and nothing is written.
  - **Hub leaves:** `ANFS_NATS_LEAVES` lists them, one user each.
  - **Leaf settings:** `ANFS_NATS_LEAF_URL`, which must not contain a user or password, and
    `ANFS_NATS_HUB_NAME`.
  - **Server identity:** for a hub or a leaf, `server_name anfs-<host>` and
    `jetstream.domain <host>`.
  - **A leaf's remote** joins as `<host>` and denies `anfs.>` both ways. Its password is
    URL-encoded.
  - **Passwords** come from the secret `ANFS_NATS_LEAF_<HOST>`: the environment first, else
    `fnox get`. A password is written only into server.conf (0600) and never printed. A missing
    one is a warning naming the `vsm secret add` to run.
  - **link.env** (0600) holds ROLE, HOST, DOMAIN, SOURCES and LEAF_ADDR (on a hub), HUB_DOMAIN and
    HUB_URL (on a leaf), and NO_PASSWORD.
  - **Consumer permissions:** reader and layer users get `$JS.*.API` consumer permissions, so a
    leaf can read the hub's stream.
- **core/anfsd 0.6.0:** `anfs bus status` gains link rows.
  - On a hub there is one row per leaf: up or down, its source's lag, and last seen (from /jsz's
    `sources[].active`, matched by `external.api`). A leaf being down is soft. A leaf that has no
    password, or that ANFS does not source, is a fail.
  - On a leaf, one row: up or down, its hub, and when it was last seen up (`link.seen`).
- **runtime (anfsd)**, two commits on `one-bus`: the host extension, link.env, sourcing,
  `anfsd-recorder-<host>`, the foreign-host guard in dispatch and the report sink, and
  `ANFS_NATS_HOST`. The details are in its README, "Several hosts, one bus".
- **stack/chorus 0.7.0:** `chorus notify run|handle|install|remove|status` and the user service
  `chorus-notify` (launchd `io.anfs.chorus-notify`, systemd `chorus-notify.service` after
  anfs-nats).
  - `post_install` writes the service when core/nats's STATE exists; `post_remove` removes it.
  - Settings: `CHORUS_NOTIFY`, `CHORUS_NOTIFY_EVENTS`, `CHORUS_NOTIFY_HOSTS` and
    `CHORUS_NOTIFY_CMD`.
  - The stack `chorus` is 0.2.0.

## Decisions

1. **A star, not two-way sourcing.** Only the hub's `ANFS` sources other streams, and nothing
   sources the hub's, so no stream sources one that sources it back. Nothing loops, and duplicates
   are not left to the 24 h dedup window. Two-way sourcing would loop each event back to its
   origin. The dedup window drops that echo only while it is under 24 h old, so after a longer
   sleep the echo is stored twice.
   - The leaf still sees the hub's events: anfsd on a leaf records the hub's `ANFS` into its own
     `.bus.jsonl` and skips its own events by id. The consumer is `anfsd-recorder-<host>`, a
     durable on the hub reached through the domain's API, so it catches up after a sleep.
   - So the star holds at the stream level and both ways at the log level: `anfs events ls` and
     `anfs report show` work on either host.
2. **The report text goes in the event, not over the bus.** `summary` holds at most 2048 bytes
   (total budget `min(2048, 3000 - the title's escaped length)`), so an event stays under the
   spec's 4096-byte line.
   - The diagnostics, which are the long part, stay on the filing host, and `report show` says so.
   - This needs no ssh, no request/reply service and no online peer: a sleeping host's report can
     still be read from the hub's log.
3. **Only the events of this host act.** Dispatch and the report sink skip another host's events,
   which they ack. The recorder records every host's events. Otherwise the hub would run the
   leaf's rules a second time.
4. **The leaf's passwords are per host, and the same secret is used on both ends.**
   `ANFS_NATS_LEAF_<HOST>` is made once with `vsm secret add`. The fnox line goes in the person's
   source, so the other host gets it from git.
   - nats-server 2.15 rejects `permissions` in `leafnodes.authorization.users` ("unknown field",
     found in the two-server test). So a leaf user has only a password and is as trusted as the
     host.
   - `anfs.>` does not cross the link on its own, because the leaf's remote denies it. The embedded
     Go test showed this deny is defensive: stream interest does not cross anyway.
5. **chorus-notify is a pull consumer, one event at a time.**
   - It runs `nats consumer next --count 1 --wait 30s`, so it returns as soon as an event comes
     and is stopped with TERM.
   - On a leaf it reads the hub's `ANFS`, so the person is notified of every host's events wherever
     the service runs.
   - The consumer's filter is the setting. If the setting changes, the consumer is made again from
     new events on.
   - Each event id is notified once (`notify.seen`).

## The two-server test (this Mac, loopback)

`two-hosts.sh all` set up two hosts on loopback, each with its own HOME and every XDG directory:
- `mini`, the hub, on ports 47301/47302 with its leaf listener on 127.0.0.1:47399.
- `mbp2`, the leaf, on ports 47311/47312.

Each host ran the nats-server v2.15.1 that core/nats pins, fetched with its sha256 checked into a
scratch HOME. Each also ran anfsd, built from runtime `one-bus` with a scratch Go 1.27.3, and
`chorus notify run` with a stub notifier. All 15 checks passed:

- A leaf's report.filed reached the hub's `ANFS` and the hub's `.bus.jsonl`.
- It was notified on the hub, and on the leaf through the hub's domain, within seconds.
- A hub event reached the leaf's `.bus.jsonl`.
- On the hub, `anfs report show r-… --host mbp2` printed the summary, and `anfs events ls` showed
  both hosts.
- Link rows were up on both hosts, then down on the hub once the leaf was stopped.
- With the leaf stopped (nats, anfsd, notify), an event emitted on it did not reach the hub. After
  a restart it caught up and was notified.
- No doubles: the hub held 3 events, the leaf 2, and each notification came once.
- Every process was stopped; the temp dirs were removed afterwards.

The run found the leafnode `permissions` error (decision 4), and an orphaned `nats` child when the
notifier was stopped. That was fixed with a background child, `wait` and a TERM trap.

## Not done here

- runtime v0.5.0 is not tagged or released. core/anfsd still pins v0.4.0, which has no host
  extension, sourcing or foreign guard; until v0.5.0 is released, the live test needs
  `ANFSD_BIN` (BACKLOG).
- This Mac's runtime clone does not have agents/04a, 06b or 06c (notify, inbox, lander), although
  core already uses them. They are probably on the other Mac, unpushed (BACKLOG).
- The live test on two Macs over the tailnet waits for the person (the plan, "Needs the person").
