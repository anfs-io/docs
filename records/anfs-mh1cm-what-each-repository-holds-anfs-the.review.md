---
type: document
kind: review
created_at: "2026-12-30T04:40:00+08:00"
description: "Every organisation's .anfs against oboe's rule: 26 rows stay, 27 are definitions for a second source, 3 instances for a space's repository, 3 unclear; moving them waits on setup's own layer, ppm file claim's default and a move for pcm, pmm, psm and stm"
generated: {by: claude-code, at: "2026-12-30T04:40:00+08:00"}
---

# Audit: what each organisation's `.anfs` holds, against oboe's rule

For [anfs-mh1cm](anfs-mh1cm-what-each-repository-holds-anfs-the.md) (oboe), its point 4 (the
person, 2026-12-30). Read only: nothing moved, no repository but this store changed.

The rule: `.anfs` holds the organisation itself (who it is, how it is organised:
`organization.yml`, its spaces, its people, its policies); a source holds definitions (packages,
containers, images, machines, blueprints, stacks, skills); a space's repository holds instances
(deployments, sites, the docs store, the fleet).

Read against the `.anfs` clones at `~/.local/share/anfs/sources/<org>/anfs` (`git ls-files`):
anfs `619449f`, rjayroach `b65fb85`, roteoh `56622f7`, rws `ff3195d`, cnfs `6f264e6`, lgat
`ee5847b`; the tools at kernel `4eaca47b`. Secrets were not read. These files are listed by name
only: every `*.env` (`packages/core/home/.config/anfs/anfs.env` in rjayroach and rws, cnfs's
`packages/rails/home/.config/anfs/tools/cnfs/cnfs.env`), rjayroach's
`packages/fnox/home/.config/fnox/secrets.toml`, `packages/tsm/home/.config/tailscale/fnox.toml` and
`packages/claude/home/.claude/settings.local.json`.

## Summary

| Organisation | Stays | To a source | To a space's repository | Unclear | Rows |
|---|---|---|---|---|---|
| anfs | 6 | 6 | 0 | 0 | 12 |
| rjayroach | 3 | 10 | 2 | 3 | 18 |
| roteoh | 4 | 0 | 0 | 0 | 4 |
| rws | 4 | 4 | 0 | 0 | 8 |
| cnfs | 5 | 4 | 0 | 0 | 9 |
| lgat | 4 | 3 | 1 | 0 | 8 |
| **All** | **26** | **27** | **3** | **3** | **59** |

What it comes to:

- **Every `.anfs` holds definitions but roteoh's.** `.anfs` is each organisation's default
  source today (`sources: {anfs: {origin: .anfs}}`), and the catalog reads every kind from it.
  Under the rule, `.anfs` stays a source of the identity kinds only (`spaces/`, `people/`; wsm and
  hrm read them there), and each organisation's definitions go to a second source it declares in
  `organization.yml` (its label is the person's to name: "Where they would go" below writes
  `<org>/<defs>`). Addresses never name a source (`cnfs/gemstash` stays `cnfs/gemstash`), so no
  reference to a moved resource changes.
- **anfs's own definitions are its test boxes and the round trips** (`tests/`, the `anfs-test-*`
  containers, images and machine). They cannot go to the kernel: `tests/roundtrip` installs
  `anfs/pi`, the extensions', and the kernel never names the extensions (`tests/layering.sh`). A
  new anfs source for the end-to-end tests, beside `kernel` and `extensions`, keeps
  `roundtrip-sources`' assumption that the checkouts sit side by side in `sources/anfs/`.
- **rjayroach is the mixed one.** Its `packages/` holds the person's own config (agents-conf,
  claude, ethereum, pjm, ssh's defaults), a tool (pjm, with its tests; host's `reminders-to-md`)
  and what describes this person's machines and fleet (ssh's `30-hosts.conf`, tsm's tailnet
  config, vsm's accounts and vaults). The first two are definitions; the third is the fleet's
  (oboe 1, 2 and 6: the operations space's repository).
- **The instances**: rjayroach's `30-hosts.conf` and tsm config (the fleet's values), lgat's
  `machines/lgat-solana` (one VM bound to the lgat space: a pmm project, `pmm.yml`, in
  lgat/technical's repository). No `.anfs` holds `nodes/` or `devices/` yet: fleet's default
  (rooster, oboe 3) changes before any are written.
- **No `.anfs` has `people/`** (hrm's) or any policy outside `space.yml`'s blocks: the identity
  side is spaces alone today.

The moves that need a tool change first:

1. **setup finds your own layer of core in `<org>/anfs` only**: `_setup_repo` in kernel
   `distro/lib/anfs/setup.sh` calls `anfs_own_layer` (`distro/lib/anfs/sources.sh`) on
   `gitsrc_dir_reply "$org/anfs"`. rjayroach's and rws's `packages/core` cannot leave `.anfs`
   until setup looks in every source of the organisation. The consumers' docs say the same
   ("Your own repo" in `kernel/docs/concepts/sources-and-the-catalog.md`, the glossary's
   *default source*).
2. **`ppm file claim` copies into the default source**: `ANFS_PPM_DEFAULT_REPO` empty is
   `ppm_user_repo` (`distro/lib/ppm/file.sh:49`), `.anfs`. It must default to the organisation's
   definitions source.
3. **Only ppm and wsm can move a resource with its history** (`ppm move`, `wsm move`, on core's
   `distro/lib/anfs/move.sh`). pcm (containers), pmm (images, machines), psm (skills) and stm
   (stacks) have no `move`: each needs its `cmd_move` on that library before cnfs's, lgat's and
   anfs's containers, images, skills and stacks move without losing history.
4. **The fleet's values have no writer or reader outside a package**: ssh's host config and
   tsm's `~/.config/tailscale/config.yml` are placed by ppm from rjayroach's packages. Moving them
   needs fleet (or pim's tailnet deployment, oboe 6) to keep them in the operations repository and
   render them onto each node; vsm writes its `accounts.yml` and `vaults.yml` "in your source"
   (their own header), so vsm's home for them is to decide (vsm waits for fleet).
5. **The spaces that mount a `.anfs`**: anfs/technical (`{source: anfs, path: anfs}`) and
   cnfs/technical (`{source: cnfs, path: anfs}`) add the new source beside it, so the space still
   sees the definitions it works on.

Found on the way (no verdict, for the person or a bug item):

- rjayroach's `packages/vsm/.../accounts.yml` and `vaults.yml` are tracked in git, though their
  header says vsm never commits them; `packages/claude/home/.claude/settings.local.json`, a
  `.local` file by its name, is tracked too (not read).
- rjayroach's `packages/ssh/home/.ssh/config.d/30-hosts.conf` has an uncommitted change.
- rws's `stacks/backplane/stack.yml` names `rws/anfs`, a package now called `rws/core`.
- lgat's `machines/lgat-solana/machine.yml` binds `~/spaces/lgat`, the spaces' old place.
- cnfs's `AGENTS.md` lists spaces it no longer has (`apps`, `appwork`, `cnfs-dev`, `orig`,
  `partitia`; it holds `technical` and `marketing`).

## anfs (`anfs-io/.anfs`)

| Path | What it is | Verdict | Where it would go | Blockers (a tool that reads it there today) |
|---|---|---|---|---|
| `organization.yml` | the organisation's name and its sources (anfs, kernel, extensions) | stays | | |
| `AGENTS.md` | what this repository is, its layout, the round trips' guide | stays | its Layout and round-trip sections go with `tests/` | |
| `CLAUDE.md` | `@AGENTS.md` | stays | | |
| `spaces/space.yml` | the root space `anfs` (its id) | stays | | wsm |
| `spaces/technical/` (`space.yml`, `AGENTS.md`) | the technical space: its repositories, psm's skills, dsm's store, agm's coordinator and guard, anfsd's approvals, routes and access | stays | | wsm, psm, dsm, agm, anfsd; its `{source: anfs, path: anfs}` mount adds the new source |
| `spaces/marketing/space.yml` | the marketing space: its repositories, its guard | stays | | wsm, agm |
| `containers/anfs-test-debian/`, `containers/anfs-test-fedora/` | the Linux test boxes (Containerfile, compose.yml, container.yml) | to a source | a new anfs source for the end-to-end tests, with `tests/` | `tests/harness` builds them from this source's path; pcm has no `move` |
| `images/anfs-dev/` | a Debian image with the toolkit from the host's sources (`from: debian-13`) | to a source | the end-to-end source, or the kernel's `images/` (it names nothing outside the kernel) | pmm has no `move` |
| `images/anfs-test-macos/` | the macOS test box's image (tart, vanilla) | to a source | the end-to-end source | `tests/roundtrip-macos` (`pmm image build anfs-test-macos`); pmm has no `move` |
| `machines/anfs-test-macos/` | the macOS test box: a machine of that image, its users and sudo settings, `/src` mounted | to a source | the end-to-end source (a definition: the box any run makes, not one host's) | `tests/roundtrip-macos` (`pmm up anfs-test-macos`; `name:` keeps its name); pmm has no `move` |
| `tests/` (`harness`, `roundtrip`, `roundtrip-macos`, `roundtrip-sources`, `lifecycle`, `lifecycle.bash`, `lifecycle.bats`, `LIFECYCLE.md`) | the toolkit's end-to-end tests: the round trips and the lifecycle loops | to a source | the end-to-end source; not the kernel (roundtrip installs `anfs/pi`, the extensions': `tests/layering.sh`) | `roundtrip-sources` takes the root as the script's `../..` (holds if the new clone is in `sources/anfs/`); LIFECYCLE.md's `anfs source pull anfs` |
| `tests/fixtures/` (`acme`, `lifecycle`) | stand-in organisations' sources the tests install | to a source | with `tests/` | the scripts read them by path |

## rjayroach (`rjayroach/.anfs`)

| Path | What it is | Verdict | Where it would go | Blockers (a tool that reads it there today) |
|---|---|---|---|---|
| `organization.yml` | the organisation's name and its one source | stays | gains the definitions source | anfs |
| `README.md` | what the repository holds, a macOS note | stays | rewritten for what stays | |
| `spaces/evals/space.yml` | the evals space: outside projects cloned to compare | stays | | wsm |
| `packages/agents/` | a rename stub for `agents-conf` (anfs-mku3m) | to a source | `rjayroach/<defs>`, or retired: its own manifest says remove it once every machine upgraded, and nothing is in production | ppm (`meta: {renamed:}`) |
| `packages/agents-conf/` | the person's instructions for every harness (AGENTS.md, linked per harness) | to a source | `rjayroach/<defs>` | ppm |
| `packages/claude/` `.claude/CLAUDE.md` | the person's Claude Code instructions | to a source | `rjayroach/<defs>` | ppm |
| `packages/claude/` `.claude/settings.local.json` | a `.local` settings file, tracked (not read) | unclear | by its name this machine's, which a source should not hold; what is in it decides | ppm links it |
| `packages/core/` (`anfs.env`, not read) | the person's layer of `anfs/core`'s settings | to a source | `rjayroach/<defs>` (whether it holds one machine's values was not read) | setup's `_setup_repo` finds the layer in `rjayroach/anfs` only |
| `packages/ethereum/` | the person's Ethereum RPC settings for the shells | to a source | `rjayroach/<defs>` | ppm |
| `packages/fnox/` (`secrets.toml`, not read) | the person's secrets' references (README) | to a source | `rjayroach/<defs>`, private | ppm; pjm and tsm depend on it |
| `packages/host/` (`Brewfile`, `Brewfile.desktop`, `install.sh`) | the apps the person's Macs get, a desktop set beside the base | to a source | `rjayroach/<defs>` (what a kind of host gets; which host is which is the fleet's) | ppm (`install.sh` runs `brew bundle`) |
| `packages/host/` `.local/bin/reminders-to-md` | a script: a tool, not config | to a source | its own package in `rjayroach/<defs>` | ppm |
| `packages/pjm/` (the tool, its tests, its config) | pjm, a tool with a bats suite, and the person's settings for it | to a source | `rjayroach/<defs>`, or the extensions if it is for everyone (its config then a layer here) | ppm; `ppm file claim` writes to `.anfs` |
| `packages/ssh/` `config.d/99-defaults.conf` | the person's ssh defaults (`ForwardAgent`) | to a source | `rjayroach/<defs>` | ppm |
| `packages/ssh/` `config.d/30-hosts.conf` | the person's hosts and their internal addresses (uncommitted change now) | to a space's repository | the operations space's repository: the fleet's nodes, rendered into ssh config | ppm places it; no tool renders ssh config from the fleet |
| `packages/ssh/` `.ssh/authorized_keys` | the public keys that may log in to the person's Macs | unclear | the person's keys are identity (hrm's `people/<handle>/person.yml` in `.anfs`); which keys reach which host is the fleet's | ppm links it (macOS only) |
| `packages/tsm/` (`config.yml`, `fnox.toml` not read) | how the person's hosts join the tailnet: tags, Tailscale SSH, MagicDNS | to a space's repository | the operations space's repository: the tailnet's values (pim's tailnet deployment, oboe 6) | tsm reads `~/.config/tailscale/config.yml`, which ppm places from this package |
| `packages/vsm/` (`accounts.yml`, `vaults.yml`) | the person's backend accounts and the vaults secrets live in | unclear | accounts and vaults for whom: an instance (the operations repository) or the person's (identity) | vsm writes them "in your source" (tracked, though its header says never committed); vsm waits for fleet |

## roteoh (`maxcole/.anfs`)

| Path | What it is | Verdict | Where it would go | Blockers (a tool that reads it there today) |
|---|---|---|---|---|
| `organization.yml` | the organisation's name and its one source | stays | | anfs |
| `AGENTS.md` | what the repository holds, its conventions | stays | | |
| `README.md` | the same, for people | stays | | |
| `spaces/technical/space.yml` | the technical space: workspace, uobcsv, infra | stays | | wsm |

## rws (`rws-io/.anfs`)

| Path | What it is | Verdict | Where it would go | Blockers (a tool that reads it there today) |
|---|---|---|---|---|
| `organization.yml` | the organisation's name and its one source | stays | gains the definitions source | anfs |
| `AGENTS.md` | what the repository holds, its conventions | stays | its What it holds rewritten | |
| `README.md` | the same, for people | stays | the same | |
| `spaces/technical/` (`space.yml`, `AGENTS.md`) | the technical space: infra, cim-lab, docs; dsm's store; its guard | stays | | wsm, dsm, agm |
| `packages/core/` (`anfs.env`, not read) | RWS's layer of `anfs/core`'s settings | to a source | `rws/<defs>` | setup's `_setup_repo` (as rjayroach's) |
| `packages/git/` | RWS's git config layer | to a source | `rws/<defs>` | ppm |
| `packages/ssh/` (`99-defaults.conf`) | ssh defaults for RWS's hosts (`ForwardAgent`, `User ansible`) | to a source | `rws/<defs>` | ppm |
| `stacks/backplane/` | the packages a backplane host gets (names `rws/anfs`, now `rws/core`) | to a source | `rws/<defs>` | stm has no `move` |

## cnfs (`cnfs-io/.anfs`)

| Path | What it is | Verdict | Where it would go | Blockers (a tool that reads it there today) |
|---|---|---|---|---|
| `organization.yml` | the organisation's name and its one source | stays | gains the definitions source | anfs |
| `AGENTS.md` | what the repository holds (its spaces' list stale) | stays | rewritten | |
| `README.md` | the same, for people | stays | rewritten | |
| `spaces/technical/` (`space.yml`, `AGENTS.md`) | the technical space: its repositories, psm's skills, dsm's store, its guard | stays | | wsm, psm, dsm, agm; its `{source: cnfs, path: anfs}` mount adds the new source |
| `spaces/marketing/space.yml` | the marketing space: gems, cli-gems | stays | | wsm |
| `containers/gemstash/` | a RubyGems mirror and private gem server | to a source | `cnfs/<defs>` | pcm has no `move` |
| `containers/ruby-ci/` | a repo's Ruby CI in a throwaway container | to a source | `cnfs/<defs>` | pcm has no `move`; the `cnfs` CLI runs it by name (an address: unchanged) |
| `packages/rails/` (`cnfs.env` not read) | the `cnfs` CLI, its Rails templates and recipes, its tests | to a source | `cnfs/<defs>` | ppm (`ppm move` exists) |
| `skills/cnfs-audit/` | a skill: audit a cnfs repository | to a source | `cnfs/<defs>` | psm has no `move`; cnfs/technical's `psm.skills` names it (an address: unchanged) |

## lgat (`lgat-io/.anfs`)

| Path | What it is | Verdict | Where it would go | Blockers (a tool that reads it there today) |
|---|---|---|---|---|
| `organization.yml` | the organisation's name and its one source | stays | gains the definitions source | anfs |
| `AGENTS.md` | what the repository holds, its conventions | stays | rewritten | |
| `README.md` | the same, for people | stays | rewritten | |
| `spaces/` (`space.yml`, `next/`, `orig/`, `technical/`, `technical/spikes/`) | the root space lgat and its four spaces, their repositories and skills | stays | | wsm, psm |
| `containers/surfpool/` | LGAT's shared local Solana chain | to a source | `lgat/<defs>` | pcm has no `move` |
| `containers/twenty/` | an open-source CRM on the shared postgres and valkey | to a source | `lgat/<defs>` | pcm has no `move` |
| `packages/solana/` | the Solana roles helper (`role`: one keypair per role, per shell) | to a source | `lgat/<defs>` | ppm (`ppm move` exists); the machine's `20-lgat.sh` installs it by address |
| `machines/lgat-solana/` (`machine.yml`, `provision/`) | one dev VM: 4 CPUs, the lgat space shared at `/workspace`, lgat's source mounted, a forward to surfpool | to a space's repository | lgat/technical's repository as a pmm project (`pmm.yml`, its steps beside it): pmm projects exist, no tool change; lgat/technical names no repository yet | pmm resolves it as the catalog's `lgat-solana`; as a project's it becomes `<project>/lgat-solana` (the VM is test data: recreated) |
