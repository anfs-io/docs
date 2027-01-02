---
type: document
kind: research
created_at: "2026-12-20T07:58:50+08:00"
description: "Today's bus, ui and space source each give a joining human the person's full reach, so this week's co-creator starts GitHub-only (consultant) and the bus and ui wait on owner accounts and ui auth."
generated: {by: claude-code, at: "2026-12-20T07:57:02+08:00"}
---

# Research: A second human co-creates: consultant by default, employee and trusted as presets

For [anfs-zzmqe](anfs-zzmqe-a-second-human-co-creates-consultant-by.md).

Read-only, 2026-12-20, against main of core (78b9700), runtime (22240c4), stack/chorus, the docs
store and the cnfs spaces. No code changed. anfs-hgiui phase 1 is refactoring chorus, wsm and
anfsd in worktrees under ~/work; this reads main only, so line numbers may move.

## Identity: how a human and their agents are named

- **chorus.** `format/write.sh` `_fmt_actor`: `CHORUS_AGENT` (set by the harness hooks:
  `lib/chorus/claude/hook`, `pi/chorus.ts`), else `human:${USER}`. `qa.sh` takes `--by` (a regex,
  not a lookup). `generated: {by: <harness>}` only under `CHORUS_AGENT`. Q&A: `asked_by.harness`,
  `answered_by`. The person-only commands (`chorus skip`, `chorus verify`, report review) refuse
  under `CHORUS_AGENT` (exit 77) and accept any human. A second person's agents that do not load
  chorus's hooks look human.
- **Git.** cnfs's partitia: 135 of the last 200 commits by the person's author; agent work carries
  `Co-Authored-By` (95) and `Claude-Session` (91), no `Chorus-Item` (cnfs is not chorus-managed).
  The author is the only identity GitHub checks; trailers are claims.
- **Events.** CloudEvents extensions `actor`, `actorspace`, `actorrole`, `host` (AGENT-NATIVE.md,
  "Decided"): written by the publisher (`ANFS_ACTOR`; land's git sets `ANFS_ACTOR=anfsd`). Nothing
  attests them.
- **Records.** anfs-vbp1v (draft): `people/<handle>.yml` with roles and the identities that map to
  them (git email, Tailscale login, harness account); never secrets. Not built. anfs-ici0c (idea):
  RACI on register notices, publish authority by ancestry or policy grant, presets
  (`startup`, `company`, `regulated`): the mechanism the levels plug into.

## The bus

- **Users** (core/packages/nats `bus.sh`, `anfs_bus_nats_conf`): `anfsd` and `admin` unrestricted;
  `reader` subscribes `anfs.>` and gets the consumer API (no stream management); a layer user per
  `ANFS_BUS_LAYERS` publishes `anfs.*.<layer>.>`: the `*` is the space, so cnfs's user may publish
  cnfs-typed events into any space, anfs-dev included.
- **One account** (`$G`); listens on 127.0.0.1:47222 (not reachable off the host).
- **Hub and leaf**: the hub listens for leaves on one address (`ANFS_NATS_LEAF_LISTEN`, the
  tailnet's), each leaf a user with a password (`ANFS_NATS_LEAF_<HOST>` from fnox) and *no
  permissions* (comment: "nats-server's leafnode authorization takes no permissions (a leaf's user
  is in the hub's account, as trusted as the host)"). The leaf's remote carries `deny_imports` and
  `deny_exports: ["anfs.>"]`: a setting on the leaf, so a host the person does not run can drop it.
  Beyond `anfs.>`, the leaf reaches every subject of `$G`, `$JS.API.>` included.
- **JetStream domains**: each host its own (`ANFS_HOST`); the hub's `ANFS` sources each leaf's via
  `$JS.<leaf>.API` (runtime `internal/bus` `SourcesOf`); a leaf's recorder keeps a durable on the
  hub's `ANFS` (`internal/recorder` `HubConfig`, "the hub's events, every host's") and writes them
  into its own `<scope>/<YYYY-MM>.bus.jsonl`. So a joined host gets every space's events.
- **Dispatch** (`internal/dispatch`): skips `ev.Foreign(d.Host)`; `cloudevent.Foreign` is `e.Host
  != "" && e.Host != host`. An event from a leaf with no host, or the hub's name, is acted on by
  the hub's rules.
- **anfs-ceeb** (plan, draft, decided in principle 2026-12-16): an account per owner, the leaf
  user bound by `account:`, a shared `agents` account with per-owner export of
  `anfs.agents.from.<o>.>` (the first attested identity), TLS on the leaf listener, bcrypt leaf
  hashes so the hub never reads another owner's vault. This is the base the levels need; it is
  per owner (rjayroach, rws, lgat, cnfs), and a person is not an owner today.
- **Can a second person's host join scoped to some spaces?** Not today. With anfs-ceeb plus a
  per-space export (`anfs.<space id>.>` for the shared spaces, a stream per importing account,
  or a filtered source), yes: subjects already lead with the space id.
- **What would they see / publish today?** Every event of every space the hub records; anything
  on any subject of the hub's account, the stream API included, and events the hub's dispatcher
  treats as its own.

## anfsd: approvals, inbox

- `approvals:` (`internal/space/approvals.go`): merge, install, push, each `person|auto`; a policy
  change is accepted only by a person at a terminal (`internal/land/policy.go`), the id typed back
  at `/dev/tty` (`cmd/anfsd/inbox.go` `atTerminal`). "The person" is whoever is at that host's
  terminal: on the co-creator's host, the co-creator. Right for their own host; it does not name
  anyone.
- The harness deny list (`internal/harness/harness.go` `Denied`: `git push`, `gh`, `sudo`, `anfs
  bus`, `anfs inbox`, ...) and `DefaultTools` (Read, Grep, Glob) bound dispatched runs; claude's
  sandbox denies reads of known secret paths.
- `rules:` and `access:` are read on start, SIGHUP and `source.updated`, no acceptance. space.yml
  lives in the owner's source (`~/.local/share/anfs/sources/cnfs` = `cnfs-io/anfs`,
  `spaces/partitia/space.yml`), linked by wsm into `~/spaces/cnfs/partitia/`.

## Spaces and access

- partitia's space.yml: `id`, `repositories` (`cnfs-io/partitia` only: `doc/` = `cnfs-io/docs` is
  cloned beside it but not declared), `skills` (cnfs's own and six third-party repos). No `access:`,
  `rules:` or `approvals:`; no key for people.
- The new keys (anfs-pvkbg, decided 2026-12-20; anfs-hgiui): `id`, `repositories`, `links`,
  `skills`, `stores`, `notices`, `guard`, `reports`, `rules`, `approvals`. A `members:` (or
  `people:`) key fits that table as a resource read by one tool (dsm, which owns stores and
  notices).
- The chorus guard and `chorus skip`: local, per host; on the co-creator's host they are the
  person. Authority is not checked across hosts: whatever they commit to a shared store is
  indistinguishable from the person's except by git author.
- The register (anfs-ici0c, anfs-zil8n): publish authority by ancestry or grant; nothing yet ties a
  grant to a person.

## Code and hosting

- `gh` is not signed in on this Mac, so cnfs-io's branch protection, rulesets, members and
  collaborators could not be read: the person checks (`gh api repos/cnfs-io/partitia/rulesets`).
- partitia's CI (`.github/workflows/ci.yml`) runs on `push` and `pull_request` and names no
  secrets. Dependabot is on.
- GitHub's own levels map well: outside collaborator per repo (consultant), org member with a
  team (employee), maintain or admin (trusted); rulesets require PRs and reviews; CODEOWNERS on
  agent-config and build paths; org-wide 2FA covers outside collaborators.
- The docs store as shared state: a co-creator's items, Q&A answers and `**Decided:**` lines are
  plain text; the person's agents read them as instructions. Review by PR is the control until
  identities are records.
- The ui (core/containers/ui `app.rb`): `may_act?` is `remote_actions || local_only ||
  loopback`; `local_only` is true with the default `ANFS_UI_BIND` loopback, and `tailscale serve`
  arrives from loopback, so every tailnet viewer acts. A Tailscale share of the Mac would give
  the sharee that, plus every other port the tailnet policy allows (SSH, the hub's 7422). Their
  own ui on their own host is the right shape at every level.

## Secrets

- Where they are: 1Password (fnox, vsm; `~/.config/fnox/` and the person's `secrets.toml`),
  OpenBao (cim sites, anfs-0pj3, anfs-j9te), cim's created credentials (Proxmox token, Grafana
  service account `cim`), NATS user files (`~/.local/state/nats/users/`), leaf passwords
  (`ANFS_NATS_LEAF_<HOST>`), Tailscale OAuth clients, GitHub and model tokens.
- A consultant reaches none of these through GitHub. Every other path (tailnet, bus, ui, SSH, a
  shared session) widens it. Agents are kept from them only in dispatched runs (sandbox
  `denyRead` block-list, `credentials.envVars` deny; anfs-i7wc notes it is a block-list, not an
  allow-list). Interactive sessions of the person's are not boxed, so a co-creator's code run
  there runs with the person's credentials: the review-before-run rule in the plan.
- cnfs's repos reference no fnox, op:// or Bao paths (a grep of partitia's .toml, .yml, .rb, .md).

## Onboarding and offboarding

- Per org: the GitHub org and rulesets, the tailnet policy, the hub, the presets, the register.
- Per person: the people record, a GitHub seat or collaborator entry, a NATS account (later), a
  tailnet user or share (later), their own vault, their own hosts and anfs install.
- Revoke today, at consultant level: remove the collaborator. At higher levels (later): disable
  the account, rotate the leaf password (anfs-ceeb's overlap scheme), remove the tailnet user,
  mark the people record ended; each an event, so the event log is the audit.
