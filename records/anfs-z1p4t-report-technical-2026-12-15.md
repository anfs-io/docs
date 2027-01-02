---
type: document
id: anfs-z1p4t
title: Report, technical
created_at: "2026-12-15T13:06:05+08:00"
kind: report
---

# Report, technical

**Period: 15 Dec 2026, 00:00 → 15 Dec 2026, 13:05 (+08)** · the first report, so it starts at the beginning of the day; the next one starts at 13:05.

*Sample, written by hand from the day's commits and docs, to shape `chorus report` (the format is
the thing to react to). Sources: this Mac's checkouts. Commits: core 10, stack 7, cnfs 5
(2 from another machine), anfs-dev 3, events 1, docs 31. Nothing pushed.*

## Needs you

1. **Push core, stack, cnfs (and docs, anfs-dev, events) together**: cnfs 0.1.9 calls `pcm bind`
   (core's pcm 0.11+); the other machine then runs `anfs src update`. Unlock 1Password's ssh agent
   first. (`records/2u8zc245ib-multi-machine.md`)
2. **Bitwarden live test**: `units/vsm/05-bitwarden/log.md`, "Live test" (~10 min).
3. **`~/scratch/vm-mac/pmm.yml`**: `shares:` → `volumes:`, `profile:` → `size:`; then
   `pmm down vm-mac-b8fb5a1f/mac` and `pmm up` there to adopt it.
4. **Tag events v1.2.0** when happy (cim's site events).
5. **macOS 27 base image** (by hand, before machines/09).
6. `ppm upgrade`; the three spaces using `skills:`'s map form; review `residue-remove.sh`.
7. **Open discussions**: push credentials (`records/ip0qz2bvxy-push-credentials.md`, options only); the
   workflow package's name (`records/mwuwe6que9-chorus.md` question 6).

## Done

**cli/09: actions speak JSON; the tool kit catches up** (core c09fae4 34a03cd, stack f9705dd;
anfs 0.23.0, ppm 0.11.0, psm 0.5.1)
- An action's `--json` is JSON Lines (item, note, warning, summary with the exit and counts,
  next); `anfs_result` is `{"result":{...}}`, typed. **Breaking:** `jq .id` → `.result.id`.
- `--json` never prompts: without `-y`, a command that would ask exits 77. `anfs rpc` passes
  `--json` to actions.
- `anfs tool check` runs every `-n` command as `-n --json`; the skill and `anfs tool new`'s
  template carry every rule since cli/07.

**vsm/05: Bitwarden, a second vault backend** (stack 12c839b 5aa601f; vsm 0.8.0, bitwarden 0.3.0)
- Decided: one fnox provider per Bitwarden vault (references name no vault); a session agent:
  `bitwarden unlock` keeps `BW_SESSION` in the OS keychain, expiring on lock, after 12 h, and at
  the next login after a reboot.
- `bitwarden status|unlock|lock|login [--apikey]|apikey set|rm`. Found: stack/1password's "vsm
  suite with the 1password plugin" had run the fake plugin all along; fixed, and the 2 real
  failures behind it.

**machines (pmm, pcm): plans 06, 07, 08** (core 6ca4f4b 43d1cad c2e28fb; pmm 0.6.0, pcm 0.11.0,
wsm 0.17.0)
- 06: one lookup library (`resolve.sh`; `catalog.sh` gone); a dependency resolves in the same or
  a lower source. psm moved onto it in the cleanup; iso not yet (blockers in BACKLOG).
- 07: `pmm.yml` in Compose's terms (`volumes:`, project naming, `name:`); networks out of
  sources (`~/.config/pmm/networks.yml`); **pcm project files**: a `compose.yml` found upward
  with `x-pcm`, `pcm init`, `-a`.
- 08: `pcm provision|deprovision` → **`bind|unbind`** (no alias; hooks renamed in stack; cnfs
  updated in the same change); `pmm logs`; space.yml's unused keys dropped, `containers:` and
  `machines:` reference lists.
- Decided with you: machines/04's five commands, 03's three questions, resources 3/4/6, networks,
  07-10's open points ("all as recommended").

**cim 0.5.0: anfs's conventions and two bug fixes** (stack 990fac5)
- Detail views, typed `--json`, a per-site lock, site events (`site.applied|failed|blocked`, in
  the registry as events 1.2.0), `meta.fnox.wrap`, `platforms: [linux]`.
- Fixed: a multi-member apply runs each member's saved plan and stops on anything unconfirmed
  (was `-auto-approve`); host fingerprints cover roles, group_vars and cim's version (**every
  host shows `changed` once after upgrading**).
- Tested on Linux in a Debian container run as a **pcm project** (pcm's first real use): 17 of
  115 failing → 118 of 118.

**pcm 0.12.0: from its first real use** (core c4f4e69): `pcm build`; `run` quiet unless `-v`;
validate refuses nested `${A:-${B}}`; `remove` names the built images it deletes or keeps.

**cnfs: polished and reconciled** (cnfs f71ab31 7c35fd9; rails 0.1.9)
- Help: a summary, the app's steps numbered (new → services → server → bootstrap → smoke), six
  topics, examples, `next:` hints; tool check clean.
- The checkout had diverged from GitHub (4 local, 3 remote commits); merged, keeping the other
  agent's `ci` change untouched. Rule recorded: cnfs is a known caller of anfs's tools; its user
  agent never changes it.

**Tests failing on main: fixed** (core 375a7ed 3fc21a7, stack 625903f): two real bugs (`iso ls`
sizes differed on macOS and Linux; garbled remotefs summaries), the rest stale tests; one test
(`image-build` 9) had never run.

**Smaller** (core a03c420 41b7ff0): `ppm remove` drops stale backups instead of restoring them;
psm's spurious note on a gone package; tool check's onboarding rule allows a product's name.
`size:` replaces pmm's `profile:` (core 3fc21a7).

## Decided (design)

- **Roadmap order**: finish the main tools, then VMs for onboarding and Tailscale; chorus last;
  cim and ctm after it (step 8).
- **Chorus** (`records/mwuwe6que9-chorus.md` 12-19): the user-level agent layer over every harness (hooks,
  the bus, the gate); the workflow a separate package of skills and declared rules; psm stays
  skills-only; dispatch, the inbox, the coordinator and `anfs interaction` move in from anfs;
  jobs (`anfs work`'s general half) go to the workflow.
- **The wheel audit** (ROADMAP step 6): what each tool adds over what it wraps; vsm, pmm and
  ppm's dotfiles first.

## Reviewed (notes, no code)

`records/kwby7lxkjb-cim-eval.md` (cim mature where used; cim/deploy/metal overlap; ctm only an intention),
`records/irwp9fu1w4-cnfs-review.md`, `records/2u8zc245ib-multi-machine.md` (four layers; herdr the cockpit),
`records/ip0qz2bvxy-push-credentials.md` (options).

## Running

setup/07 (`install.sh --sources`): review, then build.

## Next

setup/07; then the VM phase: machines/10 together, 09 after the macOS 27 image; onboarding and
Tailscale on VMs.
