---
type: unit
objective: "This host's Tailscale client: tsm installs Tailscale, joins this host to a tailnet from its config, sets its preferences and serves what serve.yml declares, and says each step plainly; the tailnet's control is its deployment's (pim), its values a fleet's"
state: active
id: umbxis6sgz
name: tsm
created_at: "2026-12-12T17:22:38+08:00"
---

# tsm

Narrowed 2026-12-30 (soccer, anfs-zob9x, Q1 b and Q2): tsm is this host's Tailscale client. The
tailnet's control (its policy file, DNS, devices' tags and approval) is pim's `anfs/tailnet`; each
node's `config.yml` and `serve.yml` will be a fleet's render (anfs-4erl5). What follows is the
unit's history.

The person, 2026-12-12: tsm "comes from when I didn't know hardly anything about tailscale".
Servers that use Tailscale belong to Ansible or similar, not anfs. anfs is for dev and backplane
hosts. "Tailscale admin stuff is still a black box to me": tsm should make it easy for a newcomer
to onboard a host and a phone.

## What tsm is today (reviewed 2026-12-12)

stack/tailscale's `tsm`: about 1,400 lines of tool, libs, tests and README.

- **Built for headless, tagged servers.**
  - One declarative `~/.config/tailscale/config.yml` (hostname, tags, ssh, DNS, routes, exit node),
    always passed in full to `tailscale up`.
  - An OAuth client secret preferred to an auth key; tags enforced with it.
- **Safety:** it refuses `exit_node` and `accept_routes` over ssh.
- **Commands:** `join`, `set`, `show`, `status`, `info`, and a `prereqs` checklist the person must
  confirm. Opt-in auto-join on install.
- **Secrets:** it re-runs under `fnox exec` with a `fnox.toml` beside the config.
- A compliant anfs tool; 24 offline tests. The README's Tailscale knowledge is good.

It doesn't fit the use case:
- **Laptops and phones are the person's own devices** (a browser login), not tagged nodes. tsm
  always wants a key.
- **One `config.yml` for every host is wrong:** the hostname differs per host.
- **The tailnet side** (who reaches whom) is only described, never checked.
- **Secrets use the old model.**
- **No platform limits:** the standard macOS app can't run Tailscale's SSH server, and its
  installer needs sudo.
- **No view beyond this node.**

## Where Tailscale configures what (for the person, and for tsm's explanations)

| Where | What lives there |
| --- | --- |
| The tailnet's policy file (console → Access controls; an API) | who reaches whom (ACLs, grants), tag owners, Tailscale SSH rules, auto-approvers |
| Tailnet settings (console → DNS, Settings) | MagicDNS; the login provider; auth keys and OAuth clients |
| Each device, in the console | rename; key expiry off; approve what it advertises (subnets, exit node); tags |
| Each device's CLI (`tailscale up`/`set`) | its name; what it advertises; accepting routes and DNS; running Tailscale SSH |

- A device proposes and the tailnet approves (subnets, exit nodes).
- A tag is declared in the policy before a device may use it.
- A new tailnet's default policy lets every device of the one person reach every other. That is
  all a one-person dev tailnet needs to start: no subnets, tags or ACL edits.

## Decisions (with the person, 2026-12-12)

1. **Scope: dev and backplane hosts and the person's phone.** Production servers are out of scope <!-- id: efv1ifiypq -->
   (Ansible). The hosts today are Macs (the laptops) and Linux hosts that run herdr.
2. **A rewrite that keeps the name.** It keeps the anfs tool shape, the README's Tailscale knowledge, <!-- id: mecdpv8buu -->
   and the ssh-session safety checks wherever routing is touched.
   - Out: OAuth clients, tags, routing flags, exit nodes, the prerequisite gate, one `config.yml`
     for all hosts.
3. **The person's devices are theirs:** browser login, no tags, no key. A headless Linux host joins <!-- id: i8rv1pev74 -->
   the same way, by a login link (or a QR code) opened on the laptop or phone. Its key expiry is
   turned off, so it doesn't drop off after 180 days: tsm says how in the console, or does it
   through the API if one is set up later.
4. **SSH the platform's way:** <!-- id: 9enlkw0623 -->
   - **macOS:** Remote Login (the system's sshd), for the person's user only, keys only. The
     standard macOS app can't run Tailscale's SSH server (verify in plan 01).
   - **Linux:** Tailscale SSH (`tailscale set --ssh`), so no keys are needed.
5. **The person starts the tailnet from scratch.** Deleting the old tailnet's devices or the <!-- id: bqktxx7jb0 -->
   tailnet is the person's, in the console. tsm gives a checklist and never automates it.
6. **Explain as it goes.** Each step says what it is doing and why, in a newcomer's terms, and <!-- id: a6hmh2ic1k -->
   gives the exact console page for what it can't do itself.

## Commands (first sketch)

| Command | Does |
| --- | --- |
| `tsm setup` | Once, for a new tailnet. A guided walk through: create the tailnet and choose the login (and why it matters), turn on MagicDNS, install the phone app and sign in with the same login, then `join` this host. It checks each step it can. |
| `tsm join` | Any later host: install check, browser login (a link or QR when headless), the host's name, SSH per decision 4, then `doctor` |
| `tsm doctor` | Is this host reachable, and why not: on the tailnet; MagicDNS resolves; other devices visible; SSH listening on the tailnet interface (Remote Login on macOS, Tailscale SSH on Linux); key expiry (headless Linux). Each failed check gives its fix |
| `tsm device ls` | The tailnet's devices: name, OS, online, owner, ssh, and this host marked (`tailscale status --json`, local, no API) |
| `tsm status` | This host, briefly |

Each command plans and confirms before changing anything (`-y`, `-n`), with `--json` on lists.

## Open questions

1. **Unattended join on a Linux host** (set up over ssh, no browser at hand): an auth key from the
   person's dev vault through vsm (`records/dzgujhsh3o-vsm.md`), declared as `meta.fnox.wrap: {tsm: [TS_AUTHKEY]}`
   (`records/9s74kxc69o-secrets.md`). Keep it as an option, or drop it for the login link?
2. **The Tailscale API** (key expiry, device names, later the policy) needs an API token or OAuth
   client. Worth it for a newcomer tool, or are console links enough?
3. **macOS install:** the `tailscale-app` cask's installer needs sudo, so `ppm install` from a
   script fails. Run it in the person's terminal (say so in `setup`), or use the Mac App Store
   version (mas), which has different limits?
4. **Is the phone an "onboarded" thing at all,** beyond `setup`'s instructions? There is nothing to
   run on it.

## Plans

Order (with the person, 2026-12-12): after `records/9s74kxc69o-secrets.md` and `records/dzgujhsh3o-vsm.md` are both
done, so a Tailscale key, if kept, is a vsm item reaching tsm by `meta.fnox.wrap`.

1. `01-join-doctor` (draft): `join`, `doctor`, `device ls` and `status` on macOS and Linux; the
   old code goes. Its six open questions (the open questions above, plus Remote Login's sudo steps
   and where per-host choices live) are settled with the person first.
2. `setup`, the guided first run, which builds on 1.
3. Retire today's code and README, keeping the knowledge.

## Items

<!-- dsm:items: generated by dsm unit sync; edits here are lost -->
- [anfs-qu9s8](anfs-qu9s8-tsm-in-core-the-tailnet-s-serves-from.md) plan, ready: tsm in core: the tailnet's serves from the CLI and a ui plugin, a secure configuration checked
- [anfs-4y7p](anfs-4y7p-join-doctor.md) plan, draft: tsm/01: join, doctor, device ls
- [anfs-xa748](anfs-xa748-tsm-moves-to-core-as-an-optional.md) plan, draft: tsm moves to core as an optional extension, with Headscale as a second control server
- [anfs-rrwzu](anfs-rrwzu-use-cases-across-organisations-a.md) idea, draft: Use cases across organisations: a consultancy on a client's bus, and a hosted monitoring service
- [anfs-4erl5](anfs-4erl5-tsm-after-fleet-renders-each-node-s.md) plan, draft: tsm after fleet renders: each node's config.yml and serve.yml, approvals rendered, teal's login
- [anfs-lyx1](anfs-lyx1-tsm-bats-test-25-expects-yes-to-be.md) bug, done: tsm.bats test 25 expects --yes to be rejected; core accepts -y/--yes on every command now
- [anfs-1gpkt](anfs-1gpkt-tsm-serve-unix-targets-in-serve-yml.md) task, done: tsm serve: unix: targets in serve.yml (tailscale >= 1.104.4; anfs-cbis5 slice b)
- [anfs-nqfrx](anfs-nqfrx-pcm-container-for-headscale-a-self.md) plan, done: pcm container for Headscale: a self-hosted control server for tsm, later on a cloud host
- [anfs-zob9x](anfs-zob9x-tsm-after-pim-the-host-s-tailscale.md) plan, done: tsm after pim: the host's Tailscale client only; the tailnet's control to pim, its values to fleet
<!-- /dsm:items -->
