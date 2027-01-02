---
type: item
id: anfs-xe2c
title: "Sources as YAML: every source cloned, only the active ones installed"
kind: plan
state: done
unit_id: vyc5p2ov6a
created_at: "2026-12-16T15:47:35+08:00"
closed_at: "2026-12-16T17:09:13+08:00"
generated: {by: claude-code, at: "2026-12-16T15:47:33+08:00"}
---

# Sources as YAML: every source cloned, only the active ones installed

## Spec

The person's idea, 2026-12-16. Today a cloned source is an active one: every user source's
layers are installed on the host and several ship an anfs layer, which conflicts (anfs-6p3i:
rws/anfs and rjayroach/anfs both ship user.list). Wanted: every Mac has every source cloned,
identical, with no conflicts; only the person's own is active.

- `user.list` and `system.list` become YAML, in the shape of `space.yml`'s repos, so a source
  can carry options:

  ```yaml
  sources:
    rjayroach: {url: git@github.com:rjayroach/anfs}
    lgat:      {url: git@github.com:lgat-io/anfs, active: false}
  ```

- **An inactive source** (`active: false`; not `skip:`, which reads as "don't clone") is cloned and
  updated like the rest; its resources are reachable only by full path (`lgat/solana`), never by
  a bare name through priority; its layers are never installed on the host.

**Decided:** (the person, 2026-12-16) two files, as now: the system list core ships, the user's
own list.
**Decided:** (the person, 2026-12-16) no migration tooling: the person converts the four hosts (two
Macs, two Raspberry Pis) by hand. Every reader of the lists switches at once (anfs src, ppm, pmm's
anfs provisioner, which writes user.list today).

Then anfs-j9p7.

Was needed from the person: convert each host's lists by hand (below), then `state: done`.

## Log

### 2026-12-16

- state: draft → done (claude-code)
Landed in core@0dd745a (anfs 0.36.0, ppm 0.12.2, pcm 0.15.2, wsm 0.17.1, pmm 0.10.2 docs only).
`~/.config/anfs/user.yml` and `system.yml` (core/anfs ships `system.yml`: stack, core), `sources:
{<alias>: {url: ..., active: false?}}`, the order the priority. `lib/anfs/sources.sh` reads them
with yq, memoized per process by content (`gitsrc_read_list`); `GITSRC_ACTIVE` beside
`GITSRC_NAMES`; `gitsrc_active`. Writers (`src add [--top] [--inactive]`, `remove`, `ssh`,
`gitsrc_add_own`) edit YAML through a link (`_gitsrc_list_edit`, not `yq -i`). An inactive source is
cloned and updated like the rest; a bare name passes over it in `resolve.sh` (`anfs_find`, so ppm's
layers, pmm, pcm, psm, stacks; `anfs_effective_ids`), wsm's bare paths, pcm's `depends:` check,
`anfs tool check <name>`, onboard's offers and profiles; its full name reaches it; a bare
dependency of its own definitions is found in it (`anfs_find`'s `own`); a "not found" names the
inactive source that has it (`anfs_inactive_hint`). `src list` has ACTIVE, `src show` Active.

**Decided:** (agent, as asked) the old format is read, never written: a `<name>.yml` not there is
read from `<name>.list` beside it (every source active); no system list at all reads core's
`system.yml` from its clone. Writers refuse an old list ("write it as user.yml first"). Cheap, and
this host kept working through the landing (`anfs src list` reads its user.list link and plain
system.list).

Tests (temp HOME): anfs sources.bats, resolve.bats, src-show.bats, src-update.bats, move.bats,
xdg.bats, tool.bats, onboard.bats (one failure, "profile: applied...", fails on main before this
too), stacks.bats's src remove test; ppm names.bats (new inactive-layer test), plan.bats; pcm
packages.bats; wsm install.bats's new inactive test. pmm provisioner unchanged in behaviour (host
mode copies every host source, inactive ones too; anfs-j9p7 owns its defaults).

Converting a host (core/anfs README, "Source lists"): `ppm install -f core/anfs` (links
system.yml; this host's `~/.config/anfs/system.list` is a plain file: `ppm file unprotect` it or
delete it first if it was protected), then in the own source write
`packages/anfs/home/.config/anfs/user.yml` from its `user.list` (each `<url>  <alias>` line becomes
`<alias>: {url: <url>}`, same order; `active: false` on the sources only reached by full name),
`git rm` the `user.list`, commit, `ppm install -f <alias>/anfs`. rjayroach and rws ship a user.list
(rws's names itself twice); lgat and cnfs ship none. Outside core: anfs-t01n (stack/git's publish
step), anfs-rqum (anfs-dev's anfs-hooks).

- 2026-12-16: both Macs converted. mbp2 by hand (rjayroach the one active user source; rws's user.yml too); Sapphire by sapphire-main, its `user` clone renamed to rjayroach with `anfs src rename` (anfs-3p0x). The two Raspberry Pis: anfs-jw4h. Follow-ups: anfs-l8k3 (done), anfs-d7ro, anfs-t01n, anfs-rqum.
