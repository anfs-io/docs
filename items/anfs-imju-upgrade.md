---
type: item
id: anfs-imju
title: "ppm upgrade"
kind: plan
state: done
unit: ppm
alias: [ppm/01]
created: 2026-12-14
objective: "ppm upgrade [pkg...] brings the software packages declared, and the packages themselves, up to date"
v1_status: "verified"
---

# 01 — ppm upgrade

Decided with the person on 2026-12-14. The name is **upgrade**, as in brew and apt: `update`
refreshes what is known (`anfs src update` pulls sources; ppm's `brew update` at most daily),
`upgrade` installs newer versions.

## What it covers

`ppm upgrade` with no names: every installed package; with names, theirs only (`ppm upgrade pcm`:
podman and varlock). ppm knows which package brought what; that is its advantage over `brew
upgrade`.

1. **brew formulas and casks the packages declare**, one batch, Homebrew's owner only (as
   install: `brew_require_owner`). Formulas pinned in brew stay pinned. Casks that update
   themselves (`auto_updates`, e.g. Herdr.app) are skipped unless `--greedy`, as brew does.
2. **mise tools the packages declare**, where their version is not pinned.
3. **Vendor installers** (herdr-core and the like): a package opts in with an `upgrade` hook in
   its install.sh (`upgrade_macos`/`upgrade_linux`, or `upgrade`); without one ppm leaves it.
4. **Packages whose version in the source is newer** (`ppm list`'s `outdated`) are re-installed
   in the same run.
5. **System packages (apt)** only with `--system`: sudo, and the whole host.

Not upgraded: brew software ppm did not install (`brew upgrade` is the tool; no `--all`).

## Behaviour

- `-n`: what would change (`brew outdated --json`, mise's, the outdated packages), nothing done.
- Output by cli/06's standard: one line per thing (`podman 5.6.1 → 5.7.0`), a summary, brew's own
  output to the run's log, `-v` live.
- Exit 0 when everything named is current or upgraded; 1 when any upgrade failed, naming it.
- Records: a package's tracker gets the version upgraded to and when.

## Later (not here)

anfsd runs `ppm upgrade -n` daily and says when upgrades wait; `anfs upgrade` for the whole host
(sources, packages, software).

## Steps

1. `-n` (what is outdated, per package) and its tests, with brew and mise stubbed.
2. brew and casks; 3. mise; 4. the `upgrade` hook and herdr's as the first user; 5. outdated
   packages; 6. `--system`; 7. AGENTS.md (ppm, hooks), help, README.
