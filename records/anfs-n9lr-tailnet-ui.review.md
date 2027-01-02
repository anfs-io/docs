---
type: document
kind: review
created_at: "2026-12-14T13:19:45+08:00"
description: The design for one anfs view of every host on the phone over the tailnet. Each UI stays on localhost, and one aggregating host gathers the others with `ssh host anfs connect` over Tailscale SSH, tagged hosts listed by tag. Also what tsm must provide, and the plans in order
---

# Review: 02-tailnet-ui, one anfs UI across the tailnet

The brief: `anfs-n9lr-tailnet-ui.md`. Its "Decided (2026-12-14)" section holds the person's decisions, which
this review turns into a design. Read for it:
- the docs: `records/orf2d5ge60-remote-agents.md`, `records/umbxis6sgz-tsm.md`, `records/anfs-4y7p-join-doctor.md` and
  `records/anfs-koe9-herdr-laptop.md{plan,log}.md`;
- core's AGENTS.md ("The toolkit API", "The listener", "Events", "Leases", "The bus");
- `core/containers/ui` (README, `app.rb`, `compose.yml`, `container.yml`) and stack/tailscale;
- hc 0.1.23 through `--help` and `hc schema` (read only).

Tailscale's current docs were checked: Serve (kb/1312), tags (kb/1068) and Tailscale SSH
(kb/1193). The runtime repo (anfsd) isn't cloned on this machine, so anfsd is described from
core's AGENTS.md.

## The design in brief

- **Each host's UI stays on `127.0.0.1`.** Nothing in anfs listens on a LAN.
- **The aggregating host's toolkit dials the others:** `ssh <host> anfs connect`, over Tailscale
  SSH. Its UI shows every host from that one page.
- **The machine list** is the online peers tagged `tag:anfs` in `tailscale status --json`, read
  by a stack/tailscale provider behind a core seam. Each host proves itself in `anfs connect`'s
  `hello`, with its own host id.
- **The events** come from each host's log through `anfs connect`, as an ordered stream: a
  cursor, a heartbeat, and `missed` then a fresh snapshot.
- **The phone (the open point):** `tailscale serve` on the aggregating host only, with identity
  headers checked against an allowlist. Recommended over an ssh port forward.
- **tsm must provide:** tags (back, for anfs hosts), Tailscale SSH on every anfs host
  (open-source `tailscaled` on Macs), the policy's tag owners, SSH rule and grants, and `serve`
  for the UI.

## What anfs has today

- **anfs-ui** (`core/containers/ui`, 0.3.4) is a Roda/Phlex/Puma app in a pcm container.
  - **Where it listens:** published on `127.0.0.1:9292`. `host_authorization` answers only to
    its own names (`ANFS_UI_HOSTS` adds more), against DNS rebinding.
  - **No login.** Actions are allowed when the port is published on loopback (`local_only`),
    or when `ANFS_UI_REMOTE_ACTIONS=1`. The documented way to expose it is
    `ANFS_UI_BIND=0.0.0.0`: the LAN, with no login. That is what the person called a security
    problem.
- **The toolkit API** (`anfs rpc`): JSON lines on stdio.
  - **Requests:** `{"run":[tool,...]}`, with `stream`, `yes` and `version`.
  - **Rules:** only the toolkit's tools, run as an argv from `$ANFS_BIN_DIR`. A `read` or
    `write` grant. Exit 77 means "needs a terminal".
  - **This is already the shape `anfs connect` needs.**
- **The listener** (`lib/anfs/listener.sh`) starts one `anfs rpc` per connection:
  - **macOS:** launchd on `127.0.0.1:47100`, with a token per grant.
  - **Linux:** systemd on the unix sockets `rpc.sock` and `rpc-write.sock`, 0600.
  - The UI reaches it with `ANFS_RPC_URL` and `ANFS_RPC_TOKEN`.
- **Events:** CloudEvents in `$XDG_STATE_HOME/anfs/events/<scope>/<YYYY-MM>.jsonl`, with
  UUIDv7 ids.
  - anfsd ships them to NATS JetStream (`ANFS`, loopback `47222`). The UI reads them as the
    `reader` user (consumer `ui`), updates one kind per event, and lists every kind again
    every 5 minutes.
  - `lease.*` events fill Spaces' Coordinator column.
- **No host identity.** Host-scope events have source `/anfs/host` and subject
  `anfs.host.anfs.…`. Space ids exist; nothing names the machine.
- **tsm today** (stack/tailscale 0.1.7) is tags and an OAuth client for headless servers. Its
  rewrite (tsm/01, deferred) removes tags and has no `serve`.

## Facts that shape the design

1. **A tag replaces a device's user identity** (kb/1068): "it's impossible for a user account
   identity and a tag identity to exist on the same device". Tailscale also says "Do not use
   tags to annotate user devices." A tag set on a device logged in by the person (in the console
   by an admin, or by `--advertise-tags` with a tag the person owns) takes its user off. Key
   expiry is unchanged until it logs in again. For anfs hosts this means:
   - **They become the tailnet's, not the person's.** That reverses tsm decision 3 for anfs
     hosts (the person's devices are theirs, with no tags).
   - **The default SSH rule** (`autogroup:member` → `autogroup:self`, `check`) no longer covers
     them. Explicit rules do (below).
   - **A connection *from* a tagged host carries the tag, not the person.** The aggregating
     host dials as `tag:anfs`.
   - **Key expiry:** a device tagged when it first logs in has it off by default, which suits
     headless hosts. A device tagged afterwards keeps its user-key expiry until it logs in
     again. tsm says so.
   - **The phone stays user-owned.** It is never tagged.
2. **Tailscale SSH** (kb/1193):
   - **`check`** re-authenticates the *initiating user* in a browser (every 12 h by default). A
     tagged source has no user to check, so tag-to-tag SSH is an `accept` rule. That suits an
     unattended aggregating host.
   - **It ignores `authorized_keys`,** so there is no forced command. Whoever the policy lets
     in gets the account's shell.
   - **The server runs on Linux, and on macOS only with the open-source `tailscale` +
     `tailscaled`.** The standard Mac app can't take Tailscale SSH. So every Mac that is an anfs
     host runs the open-source daemon (brew `tailscale`, a root system daemon). That reverses
     tsm decision 4's Remote Login for those Macs.
3. **Serve** (kb/1312):
   - **Identity headers:** `Tailscale-User-Login`, `-Name` and `-Profile-Pic`, set only for
     tailnet requests from **user-owned** callers (the phone qualifies) and stripped from
     incoming requests. `Tailscale-App-Capabilities` (v1.92+, `--accept-app-caps`) carries
     grant capabilities.
   - **The backend should listen only on localhost.**
   - **Proxying a port** needs no root and works on the open-source macOS client. HTTPS
     certificates must be on for the tailnet.
4. **`tailscale status --json`** lists each peer with `Tags`, `Online`, `DNSName`, `OS` and
   `ID`. It is local, with no API token. The local CLI is enough for the machine list.

## What `anfs connect` exposes

`anfs connect` is `anfs rpc` for a caller on another host, on stdio, started by sshd's
`tailscale` server for the account. It speaks the same JSON-lines protocol, plus:

| Request | Answer |
| --- | --- |
| `{"hello":{"generation":1,"host":"<caller id>"}}` (first line; no token over ssh) | `{"host":{"id":"<host id>","name":"<hostname>","os":"darwin","anfs":"0.x","tools":{...}},"generation":1,"features":["run","stream","events"],"grant":"read"}` |
| `{"run":[...]}`, `"stream":true`, `"yes":true` | as `anfs rpc`, under the grant |
| `{"events":{"after":{"<scope>":"<event id>",...}}}` | the stream (below), until EOF |
| `{"version":true}` | as `anfs rpc` |

- **The grant** is `--grant read|write` on the command line the caller sends. It is a
  **safeguard, not a boundary**: without forced commands (fact 2), the account's shell is
  reachable over the same ssh. The README says so plainly: "Reaching another host with Tailscale
  SSH is your account's full power on it. anfs connect's grant limits what anfs does, not what
  ssh allows."
- **`anfs schema`** prints the protocol (requests, answers, errors) as JSON Schema. It gives
  contract tests on both ends, as `hc schema` does.
- **Never refused:** `{"run":["anfs","rpc"]}` and `implode`, as today. `anfs connect` itself is
  not in `ANFS_TOOLS`'s run list.

## The aggregating host

- **One host, chosen by the person,** gathers the rest. An always-on Linux host is the natural
  choice: a laptop sleeps, and a sleeping Mac is off the tailnet. Any host can be it. Being it
  means `ANFS_HOSTS=on` (anfs.env) plus `tailscale serve` (below).
- **The dialing is done by the host's toolkit, not the container.** The UI has no ssh, and
  shouldn't. A request to the local toolkit API carries `"on":"<host id or name>"`, and `anfs
  rpc` (on the host, under the listener) keeps one `ssh -T <dns name> anfs connect --grant
  <grant>` per remote host open while a client uses it.
  - **Grant:** the remote grant is at most the local caller's. The UI's `toolkit: write` gives
    write on remote hosts only if the person decides so. Read is recommended at first.
  - **The dial command** is `ANFS_HOST_DIAL` (default `ssh -T -o BatchMode=yes`). Core knows
    ssh, not Tailscale.
- **Host keys:** Tailscale SSH presents the node's host keys, which the tailnet distributes.
  The dial must check them, not `StrictHostKeyChecking=no`. Either tsm writes a known_hosts for
  the tagged peers, from what Tailscale publishes, and the dial uses it, or stack/tailscale sets
  `ANFS_HOST_DIAL` to `tailscale ssh`, which checks them itself. Verify which in tsm's plan.
- **The UI** gains a host dimension:
  - a host column, or a per-host group in each kind;
  - a host switcher on a phone;
  - an Overview that names each host as online, unreachable or not anfs;
  - actions on another host only under a write grant.

  Its store is keyed by host id.
- **Failure:** a host that drops (asleep, offline) is shown as such with its last snapshot's
  time. The UI reconnects with backoff (1, 2, 5, 10, 30, then 60 s), as the bus does.

## The machine list

- **Source:** the online peers of `tailscale status --json` whose `Tags` contain `tag:anfs`,
  plus `Self` when tagged. Fields: `DNSName` (the dial target), `OS`, `Online`, Tailscale's `ID`.
- **Core has no Tailscale dependency.** It has a seam:
  - `anfs host ls` lists hosts from **providers**: executables in `~/.local/lib/anfs/hosts.d/`
    that print JSON lines `{name, target, online, os}`.
  - stack/tailscale ships the `tailscale` provider (`tag:anfs`, or `TSM_ANFS_TAG`).
  - With no provider, `anfs host ls` is this host alone.
- **Trust:** the list is only a candidate list. A host is shown once its `hello` answers with a
  host id. A tagged peer that doesn't run anfs shows as `not anfs`.

## Host ids

- **anfs mints its own:** `$ANFS_STATE_HOME/host/id`, made once at core/anfs's install, a
  space-id-style token (`tkj76y3nfx`). Implode deletes it. A cloned VM image gets a new one at
  first boot, as pmm does machine-id.
- **Not Tailscale's node id**, which changes when the device logs in again or the tailnet is
  started from scratch (tsm decision 5). Not the hostname, which can be renamed. Not hc's core
  id, which is per hc session.
- **`hello` carries it,** and the UI keys every row by it. Names are for display.
- **On events,** host-scope events gain the id. The extension attribute (`anfshost`) is a
  change to the events spec (anfs-io/events), so it is a cross-layer interaction. Until then,
  the stream wraps each event with its host (below), and nothing depends on the spec change.

## The event stream

- **What it reads:** each host's own event files (the source of truth), not NATS. Over ssh,
  only `anfs connect` is needed, with no NATS user and no NATS port beyond loopback. The
  aggregating host's own events keep coming from its bus, as today.
- **Shape** (hc's `events.subscribe` adapted):
  1. A **snapshot**: the caller lists each kind with `run`.
  2. `{"events":{"after":{...}}}`: each line `{"host":"<id>","event":{...}}`, in file order per
     scope. The cursor per scope is the last event id (UUIDv7), and the files are read past it.
  3. `{"heartbeat":"<time>"}` every 15 s. Silence for 45 s counts as lost.
  4. `{"missed":true}` when the cursor's month file is gone or the cursor is unknown. The
     caller lists everything again and resumes from the newest ids.
- **Delivery:** fsnotify-free in bash. The stream polls the month files every 2 s (the UI
  coalesces at 2 s anyway). A Go replacement can come with anfsd later without changing the
  protocol.
- **What the UI does with them:** the same as with bus events today (`container.*` and `lease.*`
  update from the data; `source.updated` and `podman.*` with one list), per host.

## How the phone reaches the aggregating host's UI (open: for the person)

| | `tailscale serve` on the aggregating host | An ssh port forward |
| --- | --- | --- |
| How | `tailscale serve --bg --https=443 http://127.0.0.1:9292` on that host; the phone opens `https://<host>.<tailnet>.ts.net` | an ssh app on the phone forwards a local port to `127.0.0.1:9292` on the host; the browser opens `http://localhost:<port>` |
| Who is calling | `Tailscale-User-Login` on every request (the phone is user-owned); the UI checks an allowlist | unknown to the UI: whoever holds the ssh session |
| Reach | tailnet only; the policy grants the phone 443 on that host | the phone needs SSH to the host (a policy rule from the person to `tag:anfs`), which is the account's shell |
| On iOS | works in any browser, survives backgrounding | the forward dies when the ssh app is backgrounded; needs an app that forwards (not herdr's) |
| Setup | HTTPS certificates on in the tailnet; one serve per aggregating host | an ssh app, a key or Tailscale SSH `check`, a saved tunnel |
| What the UI must add | identity header mode + allowlist; the ts.net name in `host_authorization` | nothing, but no caller identity either |

**Recommended: `tailscale serve`.**
- It works on a phone as a plain bookmark.
- The UI gets a real caller identity, so actions can follow the login rather than "any remote".
- The phone gets only port 443 on one host, not a shell on it.
- The UI keeps its loopback port: Tailscale's own advice (fact 3). The header can be forged
  only by a local process, which is already inside the boundary.
- Core stays generic: the UI learns "a proxy in front sets the caller's login in header X"
  (`ANFS_UI_IDENTITY_HEADER`, `ANFS_UI_USERS`). Only stack/tailscale knows it is Tailscale.

## What tsm must provide

The rewrite (tsm/01) has to change for this. Today it drops tags and uses Remote Login on Macs.

1. **Tags for anfs hosts.**
   - `tsm join --anfs` (or a `tsm tag` step) applies `tag:anfs`, and explains plainly that the
     device stops being the person's (fact 1).
   - The phone and the person's other devices are never tagged.
   - A first tag needs the policy's `tagOwners` (`"tag:anfs": ["autogroup:admin"]`).
   - **How a tag is applied** (tsm's open question 1 again): an admin tags it in the console
     after a browser login, tsm giving the exact page and checking `Tags` afterwards; or an auth
     key / OAuth client from the dev vault (vsm, `meta.fnox.wrap`), which tags it at login.
2. **Tailscale SSH on every anfs host:**
   - **Linux:** `tailscale set --ssh`.
   - **macOS:** the open-source `tailscaled`, not the App Store or standalone app. That is a
     change to stack/tailscale's macOS install (brew `tailscale`, a system daemon with sudo)
     and to tsm decision 4.
   - **`tsm status` checks** the SSH server is advertised.
3. **The policy:** tsm says what to paste and checks what it can (local `tailscale status`
   shows tags and SSH; the policy itself needs the API or the console, tsm's open question 2):
   ```jsonc
   "tagOwners": { "tag:anfs": ["autogroup:admin"] },
   "grants": [
     // the phone (and the person's devices) reach the aggregating host's UI through serve
     { "src": ["autogroup:member"], "dst": ["tag:anfs"], "ip": ["tcp:443"] },
     // anfs hosts reach each other for ssh
     { "src": ["tag:anfs"], "dst": ["tag:anfs"], "ip": ["tcp:22"] }
   ],
   "ssh": [
     // the aggregating host dials the others, unattended
     { "action": "accept", "src": ["tag:anfs"], "dst": ["tag:anfs"], "users": ["<the person's account>"] },
     // the person, from their own devices, with a browser check
     { "action": "check", "src": ["autogroup:member"], "dst": ["tag:anfs"], "users": ["autogroup:nonroot"] }
   ]
   ```
   A tailnet with the default allow-all policy needs only `tagOwners` and the two `ssh` rules
   at first. The grants narrow it later.
4. **`tsm serve ui [--off]`** on the aggregating host:
   - It runs `tailscale serve --bg --https=443 http://127.0.0.1:<ANFS_UI_PORT>`.
   - It writes the UI's `ANFS_UI_HOSTS` (the ts.net name), `ANFS_UI_IDENTITY_HEADER` and
     `ANFS_UI_USERS` (the person's login, from `Self`) into pcm's `local.env` for ui, then runs
     `pcm up ui`.
   - `status` checks that HTTPS certificates are on and that serve is running.
5. **The provider:** `~/.local/lib/anfs/hosts.d/tailscale`, the machine list (above).
6. **Host keys for the dial:** a known_hosts for the tagged peers, or `ANFS_HOST_DIAL=tailscale
   ssh` (verify which works unattended).

## The options, briefly (background)

| Option | Why not chosen |
| --- | --- |
| Bind the UI on the LAN or a tailnet IP (today's `ANFS_UI_BIND`) | No login. Anyone on the network can reach it |
| Per-host `tailscale serve` with links between hosts | No single view; every host published. Kept as a fallback if the aggregating host is down |
| tsnet inside anfsd | Decided against: a second tailnet device per host, anfsd a network listener |
| The phone ssh's into every host itself (herdr mobile's way) | Needs a native client anfs doesn't have |
| Riding on herdr's `hc connect` (the person's idea 2) | Dropped. hc's remote transport is ssh too, `machine.exec` doesn't stream, and its API is the full account on every machine |
| anfs enrolling hosts into herdr (the person's idea 1) | Dropped. Neither anfs nor herdr depends on the other. herdr keeps its own machine list |
| A peer network of anfs's own (as herdr's herd) | Decided against. A hosted cloud.anfs.io is a later roadmap note (the coordinator's) |

## Decisions for the person

1. **The phone's way in:** `tailscale serve` on the aggregating host (recommended), or an ssh
   port forward.
2. **Tags on the laptops:** fact 1 means a tagged Mac is no longer the person's in the tailnet.
   Confirm every anfs host is tagged, laptops included, or tag only the always-on hosts and keep
   the laptops out of the gathered view.
3. **Macs as Tailscale SSH servers** need the open-source `tailscaled` in place of the Mac app.
   Confirm, or keep Remote Login on Macs and dial them with ordinary ssh and a key (which also
   allows a forced command: `anfs connect` only).
4. **How a tag is applied:** in the console after a browser login (tsm checks), or an auth key
   or OAuth client from the dev vault (tsm's open question 1).
5. **Remote grants:** the aggregating host's view of other hosts is read-only (recommended
   first), or it may also act on them.
6. **Which host aggregates:** an always-on Linux host is recommended.
7. **`ANFS_UI_BIND`'s LAN mode:** remove it, or keep it with a warning.

## Plans, in order

| # | Plan | Where | Waits on tsm's rewrite? |
| --- | --- | --- | --- |
| 1 | **host-id**: the host id, `anfs host ls` and the `hosts.d` provider seam | core/anfs | No |
| 2 | **anfs-connect**: hello, run and stream under the grant, the event stream (cursor, heartbeat, missed), `anfs schema`, the README's power statement; `on:` in `anfs rpc` with `ANFS_HOST_DIAL` | core/anfs | No (tested over a local pipe, and ssh to localhost) |
| 3 | **ui-identity**: the identity header and allowlist, actions by login, retiring `ANFS_UI_REMOTE_ACTIONS` and the LAN bind | core/ui | No (a header in specs; a by-hand `tailscale serve` to try it) |
| 4 | **ui-hosts**: the UI's host dimension (store by host id, switcher, per-host status, the remote event streams through its toolkit API) | core/ui | No to build (two local hosts, or a pmm VM as the second); yes to use across the tailnet |
| 5 | **tsm rewrite with anfs hosts**: tsm/01 revised for tags (`tag:anfs`), Tailscale SSH on every anfs host (open-source `tailscaled` on macOS), the policy to paste and the checks, host keys for the dial | stack/tailscale | **It is the rewrite** (after secrets, vsm, herdr, cli 03-05, onboarding) |
| 6 | **tsm serve and the provider**: `tsm serve ui`, the `hosts.d/tailscale` provider, `status` rows for serve and certs | stack/tailscale | **Yes** (builds on 5) |
| 7 | **the events spec**: `anfshost` on host-scope events (anfs-io/events), anfsd stamping it | anfs-io/events, runtime | No; optional (the stream wraps events with the host until then) |
| 8 | **end to end**: the phone opens the aggregating host's served UI and sees a Mac and a Linux host, with events live | the person | **Yes** (needs 5 and 6) |

Plans 1 to 4 (and 7) can go ahead now. 5, 6 and 8 are the parts that wait on tsm's rewrite. Until
then, the aggregating host can be tried with a hand-written `tailscale serve` line and a hosts
provider listing fixed names.
