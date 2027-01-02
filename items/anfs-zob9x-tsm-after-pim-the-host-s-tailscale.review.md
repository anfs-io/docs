---
type: document
kind: review
created_at: "2026-12-30T05:57:29+08:00"
description: "tsm is almost all the host's Tailscale client, which no provider can replace: shrink it to that client, its control parts to pim and its inputs (config.yml, serve.yml) rendered by fleet per node"
generated: {by: claude, at: "2026-12-30T05:57:29+08:00"}
---

# Review: tsm after pim: the host's Tailscale client only; the tailnet's control to pim, its values to fleet

For [anfs-zob9x](anfs-zob9x-tsm-after-pim-the-host-s-tailscale.md) (soccer). Read only: no code
changed, no `tailscale` or `tsm` command that changes anything was run, no secret read.

Read at kernel `c3f6b5db`, extensions `c14a9078`, sdk `2fb9c4d9` (main each): tsm's package
(`kernel/packages/tsm`: `bin/tsm`, its libraries, `dvm.d/tsm/tailnet`, the install hooks, the
README, `tsm.bats` and `tailnet.bats`), its help, everything outside it that names it, pim's
`anfs/tailnet` blueprint (`extensions/blueprints/tailnet`), and the items badger (anfs-gu7u9),
jar (anfs-boxs0), oboe (anfs-mh1cm) and its audit, wombat (anfs-imyze), talc (anfs-xd0jk), onyx
(anfs-qu9s8), teal (anfs-4y7p), sprinkle (anfs-xa748), the unit `tsm`, and `dsm search tsm`'s hits.

## Summary

- **What tsm is**: an optional package (`anfs package install anfs/tsm`, layer
  `fleet-extensions`), about 1,340 lines (`bin/tsm` 663, its libraries 578, the dvm adapter 95)
  and 61 tests (its README says 47). It installs Tailscale and ships `tsm`, which joins this host
  from `~/.config/tailscale/config.yml` and serves what `~/.config/tailscale/serve.yml` declares.
- **Nearly all of it is the host's client**: installing the app or tailscaled, `tailscale up`
  with a key and the full set of flags, `tailscale set`, `tailscale serve`, and reads of `status`
  and `serve status`. Tailscale's API, and so its provider and pim, never reach tailscaled on a
  host: none of this can move to pim.
- **Its control parts are small**: the prerequisites (`tsm help prereqs` and the gate that asks
  for them: tag owners, the SSH grant, the OAuth client), the dvm adapter's `approve` and
  `remove` (Tailscale's API with `TS_API_KEY`, by curl), and onyx's admin API and policy, never
  built (`tsm policy show`), though ui-kit's `Anfs::Writers` calls `tsm.policy.show` today and
  falls back to `ANFS_UI_WRITERS`.
- **What moves is tsm's input**: `config.yml` is one file every host shares, from rjayroach's
  user repository (oboe's audit: an instance, for the operations repository); `serve.yml` is
  written by hand on each host (and by cim's telemetry play on rws's node2). badger decides both
  are fleet's: each node's join from its `node.yml` over `fleet.yml`'s defaults (Spec 3), each
  node's `serve.yml` rendered and linked (Spec 6, Q8 a).
- **Verdict**: shrink tsm to the host's Tailscale client, not retire it (Q1).

## The commands

Planes: **(a)** the tailnet's control (its policy, DNS, tags, keys, settings), now pim's through
Tailscale's provider; **(b)** the host's client (install, login, preferences, its serve and
funnel config, its exit node, reads of its state); **(c)** other.

| Command | What it does | Who calls it | Plane |
|---|---|---|---|
| `tsm join` (`node join`) | Joins the host: reads `config.yml`, checks the operator (Linux: root or tailscaled's operator), refuses `exit_node` and `accept_routes` over SSH without `-y`, asks for the prerequisites once, resolves `TS_AUTHKEY` (the environment, or the secrets tool `ANFS_TSM_SECRETS_CMD`, re-running itself under its `exec`), tells an OAuth client secret from an auth key and refuses an OAuth secret without tags, then `tailscale up --auth-key=file:/dev/fd/3` with every flag the config sets, its output masked. Already joined: runs `apply`. Grant `terminal`: never through the toolkit API (77) | The person at a terminal; the package's `post_install` with `ANFS_TSM_AUTOJOIN` (`join --yes`); the SDK's `tsm.node.join` (refused, terminal); core's `host.bats` (a job sandbox refuses it) | (b); its `tags` are advertised at the join, which an OAuth secret needs, and the tag owners they need are (a) |
| `tsm apply` (`node apply`) | `tailscale set` with the config's preferences on a joined host, no new login; tags excepted (join time only) | The person; `join` when already joined; `host.bats` (refused in a sandbox) | (b) |
| `tsm render` (`node render`) | Prints the `up` and `set` flags the config makes, the key masked, and whether the node is tagged or user-owned; writes nothing | The person (to paste into a bug report); the SDK | (b), a read |
| `tsm status` (`node status`) | `tailscale status`, what follows passed on | The person | (b), a read |
| `tsm show` (`node show`) | Paths, the CLI and its version, whether tailscaled answers, the operator, how the key is handed over, the secrets tool, the prerequisites' acknowledgement | The person; the SDK | (b), a read |
| `tsm serve list` | One row per URL this host serves (`tailscale serve status --json`, `status --json`): target, funnel, port, kind, online; never fails. Grant `read` | The fleet ui plugin's Phone (`tsm.serve.list` through the toolkit API: "Open on your phone", its QR code); `containers/fleet-ui` (to be removed, badger Q6); the SDK and its model's kinds; the docs (dashboard-app, grafana-on-the-tailnet, penpot's README) | (b), a read |
| `tsm serve apply` | Serves what `serve.yml` declares (HTTPS port, path, a loopback or `unix:` target on this host): sets what is missing or different, leaves what matches, reports a serve it does not declare as `kept` and never removes it; never turns on funnel and warns of it; checks a `unix:` target (Linux, tailscale 1.104.4 or newer, a socket, no link) and uses sudo then. Grant `terminal` | The person; `post_install` when `serve.yml` exists; cim's pcm-telemetry play on rws's node2 (writes `/grafana` into `serve.yml`, then runs it: `cim.bats` 5640); the guides dashboard-app and grafana-on-the-tailnet, telemetry's README; `host.bats` (refused in a sandbox) | (b) |
| `tsm installation validate` | Rows: `config.yml` parses, the credential resolves and its kind, tags against the credential, the operator. tsm fills core's installation family with its own checks | The person; `tsm help prereqs` points here | (b), with one (a) hint (tags must be in tag owners) |
| `tsm help prereqs` and the prerequisite gate | The manual setup once per tailnet: tag owners in the policy file, an OAuth client with the auth keys scope, the secret stored as `TS_AUTHKEY`, an SSH grant for the tag; the first `join` asks for it and keeps an acknowledgement keyed on the tags (`~/.cache/anfs/tools/tsm/prereqs-ack`) | The person; `join` | (a): tag owners and the SSH grant are the policy pim applies now; the OAuth client is the person's, in the admin console |
| `tsm help join`, `tsm help environment` | The first join and the config's keys; where tsm finds tailscale and its files | The person | (c) |
| `tsm config list\|get\|set` | tsm's settings (`tsm.env`, `tsm.local.env`): the key handoff, auto-join, the secrets tool and its files, tailscale's directory | The person; the dvm adapter (`tsm config get ANFS_TSM_SECRETS_CMD`) | (c) |
| `tsm git`, `completion`, `help` | Core's standard commands | | (c) |
| The package's install | macOS: the `tailscale-app` cask and a `tailscale` shell function for the CLI inside the app; Linux: Tailscale's own installer, then tailscaled's unit enabled; `post_install`: `serve apply` when `serve.yml` exists, `join --yes` with `ANFS_TSM_AUTOJOIN`; `post_remove`: leaves Tailscale and the node, says how to leave | `anfs package install anfs/tsm` | (b) |
| `dvm.d/tsm/tailnet facts` | This host's node (`{node, name, os}`) from `tailscale status --json` | dvm's `join` (`anfs device join`), records it in the host's record; fleet's join later (`identities:`, the fleet design) | (b), a read |
| `dvm.d/tsm/tailnet approve <node>` | Authorizes the node: `POST /api/v2/device/<node>/authorized`, `TS_API_KEY` from the environment or the secrets tool | dvm's `approve` on the hub | (a) |
| `dvm.d/tsm/tailnet remove <node>` | Deletes the node: `DELETE /api/v2/device/<node>`; gone is done | dvm's `revoke` when no join of the host is active | (a) |

### config.yml's keys

| Key | What it sets | Plane | Where its value comes from after badger |
|---|---|---|---|
| `hostname` | The node's name (its MagicDNS name) | (b) | `node.yml`'s `tailnet:` (the node's id by default) |
| `tags` | Tags advertised at the join | (b) at the join; (a) after: pim's `device_tags`, its owners pim's policy | `node.yml`'s `tailnet:` over `fleet.yml`'s defaults, rendered both into the join and into `device_tags` |
| `ssh` | Runs Tailscale's SSH server on the node | (b); who may use it is a grant, (a) | `node.yml`, the grant in the rendered policy |
| `accept_dns` | Uses the tailnet's DNS | (b); MagicDNS and the nameservers are (a), pim's | `node.yml` |
| `accept_routes`, `exit_node` | Takes other nodes' routes, sends all traffic through a node | (b) | `node.yml` |
| `advertise_routes`, `advertise_exit_node` | Offers routes or an exit | (b); approving them is (a): auto-approvers in the policy, or the provider's subnet routes | `node.yml`, the approval in the rendered policy |
| `operator` | The Linux user tailscaled takes changes from | (b) | `node.yml`'s `operator:` (badger Spec 3) |

## Who depends on tsm, and on the tailnet

- **Through the toolkit API**: the fleet ui plugin (`packages/fleet/ui`: Phone and nodes read
  `tsm.serve.list`; its "not on your tailnet yet" card shows a hand-run `tailscale serve --bg
  9292`, yam anfs-aac8u's bug); `containers/fleet-ui` (the same, to be removed); ui-kit's
  `Anfs::Writers` (`tsm.policy.show`, which tsm has no command for; the ui's README says "listed in
  tsm's policy"); the SDK's generated `tsm.rb` and its model (`tailnet-nodes`, `tailnet-serves`).
- **dvm**: names no provider; finds the adapter at `~/.local/lib/dvm.d/*/tailnet`.
- **cim** (rws's now, kb17o): its pcm-telemetry play writes `serve.yml` on a site host and runs
  `tsm serve apply` there.
- **core**: `host.bats` (a job sandbox refuses `join`, `apply`, `serve apply`), `rpc-declared.bats`
  (tsm's grants), `job.bats` (`anfs_lib_dir tsm`), `mask.sh` (`ts_relay` its first user),
  `paths.sh` (`anfs_load_conf tsm` in a hook). No agent harness's hook calls tsm (the claude
  package has none); agents are kept off it by the `terminal` grant, the sandbox and the briefs.
- **anfsd, nats and the ui need the tailnet, not tsm**: the bus link over the tailnet (dresser
  anfs-74cd8: the leaf dials tcp 7422), the ui at its `ts.net` name (`ANFS_UI_HOSTS`; every
  `ANFS_DSM_UI_URL` link), writes allowed by serve's `Tailscale-User-Login`. They need the host
  joined and its serve in place: the client's work, whatever runs it.

## The overlaps with pim and fleet

| What | tsm today | pim (`anfs/tailnet`) | fleet (badger) | Where it goes |
|---|---|---|---|---|
| Tag owners, grants, SSH rules | Prose in `help prereqs`; the gate asks | `policy` (`tailscale_acl`) | renders it (Spec 7) | pim; the prose goes |
| MagicDNS, nameservers | `accept_dns` only, the host's side | `magic_dns`, `nameservers` | renders them | pim; `accept_dns` stays tsm's |
| A device's tags | advertised at the join | `device_tags` | renders them by node id | both, from one value in `node.yml` |
| Approving a device | the adapter's `approve` (API) | left out by jar ("a join's step, fleet's"); the provider has `tailscale_device_authorization` | its nodes and fleet devices are the list | Q6 |
| Deleting a device | the adapter's `remove` (API) | no provider resource deletes a device | `fleet leave`, a revoked fleet device | the adapter's, an API call |
| Key expiry, route and exit approval, tailnet settings | the console (teal says how) | not yet (the provider's device key, subnet routes, tailnet settings) | would derive them | pim, later steps |
| Auth keys and the OAuth client | `TS_AUTHKEY` from a secrets tool; the client made by hand | later (`tailscale_tailnet_key`, after encrypted state, sushi anfs-f1fr3) | the credential by reference | pim later; the OAuth client the person's |
| The join's values | one `config.yml`, rjayroach's, for every host | | `node.yml`'s `tailnet:` over `fleet.yml`'s defaults (Spec 3) | fleet renders, tsm reads (Q3) |
| What a host serves | `serve.yml` by hand; `serve apply` | | rendered per node, linked (Spec 6, Q8 a) | fleet renders, tsm applies (Q4, Q5) |
| A second control server | sprinkle's Headscale: decided, not built | a second implementation of `anfs/tailnet`, when one runs | | a `login_server` value for the join; nothing until an organisation runs one |

## What only a host can do

A provider calls Tailscale's API; it never reaches the client on a host. So these stay on the
host, whatever runs them:

1. Installing the app (macOS) or tailscaled and its unit (Linux), and the `tailscale` shell
   function on macOS.
2. Logging the client in: with a key (`tailscale up --auth-key`), or a browser login for a
   person's own host.
3. The host's preferences: its name, Tailscale's SSH server, taking DNS and routes, offering
   routes or an exit, the exit node it uses, the Linux operator, and the SSH-session guard on
   the two that can cut a remote session.
4. Its serve and funnel config, `unix:` targets' checks and the sudo they need.
5. Reading its own state: `status`, `serve status`, the node's id for the fleet's records.

## What can go

- `tsm help prereqs`' tag owners and SSH grant, and the prerequisite gate with its cache, once
  the policy is pim's: a check that a node's tags are in the rendered policy replaces them
  (`fleet node validate`).
- The one shared `config.yml` (rjayroach's `packages/tsm`, oboe's audit row) once fleet renders
  each node's.
- `ANFS_TSM_AUTOJOIN` and the install's `serve apply`: a package that joins and serves when it is
  installed is a change no plan shows (Q3).
- onyx's admin API (`tsm policy show|apply|revert`), never built, and the call ui-kit makes for it
  (Q8).
- The README's drift: 47 tests for 61; "`join` and `set` take `-n`" for `join` and `apply`.

## What moves

- **To fleet**: the join's values (`node.yml`'s `tailnet:`), each node's `config.yml` and
  `serve.yml` rendered and linked, the node's tailnet id gathered at `fleet join` (through the
  adapter's `facts`), the fleet device's record. Who runs `tsm join` and `tsm serve apply` on a
  remote node is sketch's (anfs-twrei).
- **To pim**: tag owners, grants, SSH rules, DNS and device tags (jar, done); device approval
  (Q6), key expiry, route approval, tailnet settings and auth keys as later steps of the
  blueprint.
- **Stays in tsm**: the client's install, the join, the preferences, serve apply (learning to
  remove, Q4), the reads (`status`, `show`, `render`, `serve list`), `installation validate`, the
  key handling (an OAuth secret or an auth key, never in argv, masked), and the adapter's `facts`
  and `remove`.

## Questions for the person

1. **Retire tsm, or shrink it to the host's client** (the frontier). a) retire: fleet runs
   `tailscale` on each node itself; b) shrink tsm to the host's Tailscale client (install, join
   from a rendered file, preferences, serve apply, the reads, validate), its control parts to pim,
   the adapter's `remove` kept; c) keep it as it is. Rec: b. No provider reaches a host's
   client; fleet, like dvm, names no provider and calls an adapter; tsm still works on a host
   with no fleet (the person's laptop before its join, LGAT's Mac). Reverses: the unit's
   objective (a newcomer's onboarding) and teal's rewrite scope, narrowed to the client.
2. **Its name.** Keep `tsm` and `anfs/tsm`, described as "this host's Tailscale client"; the
   unit's objective reworded to it. Rec: yes (sprinkle's Proposal 1 kept the name; a rename is
   churn in the SDK, the ui plugin and the docs for no new meaning).
3. **Where the join's values come from, and who joins.** fleet renders each node's `config.yml`
   from `node.yml`'s `tailnet:` over `fleet.yml`'s defaults into `fleet/nodes/<id>/`, linked as
   `~/.config/tailscale/config.yml` on the node, as `serve.yml` (badger Q8 a) and `machine.yml`
   are; tsm reads the file and never fleet; rjayroach's shared `config.yml` goes; the package's
   install only installs (no `ANFS_TSM_AUTOJOIN`, no `serve apply` in `post_install`): the join
   and the serve are commands the person runs, or fleet's step on a node. Rec: yes. Reverses:
   the auto-join on install.
4. **What `serve apply`'s removal removes** (badger Q8 a: "learns to remove what the file
   drops"). a) tsm records what it set (in its state) and removes an entry it set that the file
   no longer declares; a serve it never set stays `kept`; b) the file is the whole truth: every
   serve it does not declare is removed. Rec: a, shown in `-n` first; b would take away a serve
   a person or another tool set by hand without warning.
5. **One writer of `serve.yml`: fleet.** On a fleet node the file is rendered, never written by
   hand or by another tool; cim's pcm-telemetry play (rws's) records a fleet service for Grafana
   instead of writing `/grafana` into the file, asked of rws/technical as an interaction. Rec: yes.
6. **Approving and deleting a device.** a) approval through pim: the fleet's nodes and fleet
   devices rendered as the authorized list (`tailscale_device_authorization`), reviewed in the
   diff, applied by the person; deletion stays the adapter's API call (no provider resource
   deletes a device), `facts` stays; b) both stay the adapter's, at dvm's join and revoke; c) both
   through pim (not possible for deletion). Rec: a. Its cost: where the tailnet's device approval
   is on, a new node waits for the person's apply. Reverses: jar's "device authorization, a join's
   step, fleet's".
7. **A person's device.** A person's phone, tablet or computer is a fleet device (badger Spec 5):
   the Tailscale app, the person's own browser login, no key, no tags, nothing of anfs on it;
   `fleet device` records it and pim's render grants it. A person's laptop that is a fleet node
   (this Mac, roteoh/mbp2, user-owned: dresser) joins by `tsm join` in a login mode, no key (teal's
   join), its values from its entry; teal (anfs-4y7p) is folded into this item's build, its
   `doctor` and `device ls` kept (both the host's reads). Rec: yes.
8. **The control leftovers in tsm go.** The prerequisite gate and `help prereqs`' policy parts
   (replaced by `fleet node validate`'s tags check); onyx's admin API dropped and its policy
   narrowed to the client's checks (funnel off, a serve's target on loopback only, an app
   trusting serve's identity only when nothing else reaches it); the ui's writers no longer "tsm's
   policy": `ANFS_UI_WRITERS` until fleet devices carry grants, then fleet's; ui-kit's
   `tsm.policy.show` call removed. Rec: yes. Reverses: onyx's decision (the person, 2026-12-23)
   that tsm's policy lists the ui's writers.
9. **The words** (`domain-modeling`). a) **tailnet** a consumers' term: "the private network
   your hosts and devices share, run by Tailscale (or Headscale)"; b) Tailscale's own words
   always qualified, since the glossary's **join** is the bus's link and its **policy** a space's
   value: "a tailnet join", "the tailnet's policy file"; c) tsm's help and README say "this host",
   since the glossary's **machine** is a VM pmm runs. Rec: yes to a, b, c.
